/**
 * Main resources for Vault deployment.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

locals {
  namespace = data.terraform_remote_state.gke_man.outputs.kubert_security_namespace
  sa_secret_name = "kms-sa"
  sa_secret_key_name = "credentials.json"

  vault_key_ring_id = data.terraform_remote_state.kms.outputs.key_ids["tc-tekstack-na-ne2-gke-vault-key"]
  split_id = split("/", local.vault_key_ring_id)

  key_project = local.split_id[1]
  key_region  = local.split_id[3]
  keyring     = local.split_id[5]
  key_name    = local.split_id[7]

  vault_cert_path = "/vault/certs/vault-server"

  vault_init_script_config_name = "vault-init-script-config"
  vault_init_script_file = "vault-init-script.sh"

  values_config = templatefile("${path.module}/vault_config.tpl", {
    enable_metrics = var.enable_metrics
    configure_sso_database = var.configure_sso_database
    configure_langflow_database = var.configure_langflow_database
    prometheus_retention_time = var.prometheus_retention_time
    vault_data_mount_path = var.vault_data_mount_path
    fullname_override = var.fullname_override
    namespace = local.namespace
    vault_cert_path = local.vault_cert_path
    sa_secret_key_name = local.sa_secret_key_name
    key_project = local.key_project
    key_region = local.key_region
    keyring = local.keyring
    key_name = local.key_name
    vault_server_cert_secret_name = var.vault_server_cert_secret_name
    sa_secret_name = local.sa_secret_name
    vault_init_script_config_name = local.vault_init_script_config_name
    database_sso_tls_secret_name = var.configure_sso_database ? try(data.terraform_remote_state.es_man[0].outputs.database_sso_tls_secret_name, null) : ""
    database_langflow_tls_secret_name = var.configure_langflow_database ? try(data.terraform_remote_state.es_man[0].outputs.database_langflow_tls_secret_name, null) : ""
    database_sso_volume_mount_path = var.database_sso_volume_mount_path
    database_langflow_volume_mount_path = var.database_langflow_volume_mount_path
    vault_init_script_file = local.vault_init_script_file
  })
}

# Create service account for KMS access
module "sa" {
  source            = "../../../../../../modules/iam_service_account"
  project_id        = var.project_id
  name              = var.vault_service_account_name
  generate_key      = true
  iam_project_roles = {
    "${var.project_id}" = [
      "roles/cloudkms.viewer" # to access KMS for auto unseal
    ]
  }
}

# Bind SA to KMS key ring
resource "google_kms_key_ring_iam_member" "kms" {
  key_ring_id = data.terraform_remote_state.kms.outputs.keyring.id
  role        = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member      = "serviceAccount:${module.sa.email}"
}

# Save the SA key into kubernetes secret
resource "kubernetes_secret" "sa" {
  metadata {
    name      = local.sa_secret_name
    namespace = local.namespace
  }
  data = {
    "${local.sa_secret_key_name}" = base64decode(module.sa.key.private_key)
  }
}

# Create config map to store the scripts
resource "kubernetes_config_map" "vault_script" {
  metadata {
    name      = local.vault_init_script_config_name
    namespace = local.namespace
  }
  data = {
      "${local.vault_init_script_file}" = templatefile("${path.module}/vault_init_script.tftpl", {
        vault_root_token_secret_name = var.vault_root_token_secret_name
        project_id                   = var.project_id
        region                       = var.region
        access_token                 = data.google_service_account_access_token.default.access_token
        hostname                     = "${var.fullname_override}-0"
      })
  }
}

# Deploy Vault chart
resource "helm_release" "vault" {
  repository       = "https://helm.releases.hashicorp.com"
  chart            = "vault"

  name             = var.chart_release_name
  version          = var.chart_version
  namespace        = local.namespace
  recreate_pods    = true # for the updates for the statefulset pods

  # helm values
  values = [
    "${file("values.yaml")}",
    local.values_config,
    yamlencode({server={resources=var.server_resources}}),
    yamlencode({injector={resources=var.injector_resources}}),
  ]

  set {
    name  = "server.logLevel"
    value = "info"
  }

  # Raft data storage
  set {
    name  = "server.dataStorage.size"
    value = "10Gi"
  }
  set {
    name  = "server.dataStorage.storageClass"
    value = data.terraform_remote_state.gke_man.outputs.storageclass_standard_retain_wait
  }
  set {
    name = "server.dataStorage.mountPath"
    value = var.vault_data_mount_path
  }

  # set injector namespace selector
  set {
    name  = "injector\\.namespaceSelector"
    value = yamlencode({
      matchLabels = {
        "${var.vault_injector_namespace_label_selector.key}" = var.vault_injector_namespace_label_selector.value
      }
    })
  }

  # set injector webhook
  set {
    name  = "injector.webhook.annotations"
    value = "cert-manager.io/inject-ca-from: ${local.namespace}/${var.vault_injector_cert_name}"
  }

  # set injector TLS
  set {
    name  = "injector.certs.secretName"
    value = var.vault_injector_cert_secret_name
  }

  # set ingress class name
  set {
    name  = "server.ingress.ingressClassName"
    value = data.terraform_remote_state.ingress.outputs.ingress_class_name
  }
}

data "kubernetes_service" "active_service" {
  depends_on             = [ helm_release.vault ]
  metadata {
    name      = "${var.fullname_override}-active"
    namespace = local.namespace
  }
}

# Update the vault active service to be used as internal load balancer service
module "kubectl" {
  depends_on             = [ helm_release.vault, data.kubernetes_service.active_service ]
  source                 = "../../../../../../modules/kubectl_wrapper"
  cluster_name           = data.google_container_cluster.cluster.name
  cluster_ca_certificate = data.google_container_cluster.cluster.master_auth[0].cluster_ca_certificate
  kube_host              = "https://${data.google_container_cluster.cluster.private_cluster_config[0].private_endpoint}"
  always-apply           = true
  command                = "kubectl patch svc ${data.kubernetes_service.active_service.metadata[0].name} -n ${local.namespace} --type=merge -p '{\"spec\": {\"type\": \"LoadBalancer\", \"loadBalancerIP\": \"${data.terraform_remote_state.vpc.outputs.gke_internal_ingress_ip.address}\"}, \"metadata\": {\"annotations\": {\"networking.gke.io/load-balancer-type\": \"Internal\"}}}'"
}


module "conditional_output_sso" {
  source                          = "./modules/conditional_output"
  database_volume_mount_path = var.database_sso_volume_mount_path

  count = var.configure_sso_database ? 1 : 0
}

module "conditional_output_langflow" {
  source                          = "./modules/conditional_output"
  database_volume_mount_path = var.database_langflow_volume_mount_path

  count = var.configure_langflow_database ? 1 : 0
}
