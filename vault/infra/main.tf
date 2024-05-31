/**
 * Main resources for Vault deployment.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

locals {
  namespace = data.terraform_remote_state.gke_man.outputs.kubert_security_namespace
  sa_secret_name = "kms-sa"
  sa_secert_key_name = "credentials.json"

  vault_key_ring_id = data.terraform_remote_state.kms.outputs.key_ids["tc-tekstack-na-ne2-gke-vault-key"]
  split_id = split("/", local.vault_key_ring_id)

  key_project = local.split_id[1]
  key_region  = local.split_id[3]
  keyring     = local.split_id[5]
  key_name    = local.split_id[7]

  vault_cert_path = "/vault/certs/vault-server"

  vault_init_script_config_name = "vault-init-script-config"
  vault_init_script_file = "vault-init-script.sh"

  values_config = <<EOF
server:
  ha:
    raft:
      config: |
          ui = true

          listener "tcp" {
            tls_disable = 0
            address = "[::]:8200"
            cluster_address = "[::]:8201"

            tls_cert_file      = "${local.vault_cert_path}/tls.crt"
            tls_key_file       = "${local.vault_cert_path}/tls.key"

            tls_require_and_verify_client_cert = "true"
            tls_client_ca_file = "${local.vault_cert_path}/ca.crt"
          }

          telemetry {
            prometheus_retention_time = "${var.prometheus_retention_time}"
            disable_hostname          = true
          }

          storage "raft" {
            path = "${var.vault_data_mount_path}"
            retry_join {
              auto_join = "provider=k8s label_selector=\"app.kubernetes.io/name=${var.fullname_override},component=server\" namespace=\"${local.namespace}\""
              auto_join_port = 8200
              leader_tls_servername = "${var.fullname_override}"
              auto_join_scheme = "https"
              leader_ca_cert_file = "${local.vault_cert_path}/ca.crt"
              leader_client_cert_file = "${local.vault_cert_path}/tls.crt"
              leader_client_key_file = "${local.vault_cert_path}/tls.key"
            }
          }

          service_registration "kubernetes" {}

          seal "gcpckms" {
              credentials = "/vault/kms/${local.sa_secert_key_name}"
              project     = "${local.key_project}"
              region      = "${local.key_region}"
              key_ring    = "${local.keyring}"
              crypto_key  = "${local.key_name}"
          }
  volumes:
    - name: "certs"
      secret:
        secretName: "${var.vault_server_cert_secret_name}"
    - name: "kms"
      secret:
        secretName: "${local.sa_secret_name}"
    - name: "scripts"
      configMap:
        name: "${local.vault_init_script_config_name}"
        defaultMode: 0777
    - name: "database-sso"
      secret:
        secretName: "${data.terraform_remote_state.es_man.outputs.database_sso_tls_secret_name}"
  volumeMounts:
    - name: "certs"
      readOnly: true
      mountPath: "${local.vault_cert_path}/"
    - name: "kms"
      readOnly: true
      mountPath: "/vault/kms"
    - name: "scripts"
      mountPath: "/vault/scripts"
    - name: "database-sso"
      readOnly: true
      mountPath: "${var.database_sso_volume_mount_path}"
  extraEnvironmentVars:
    VAULT_CACERT: "${local.vault_cert_path}/ca.crt"
    VAULT_CLIENT_CERT: "${local.vault_cert_path}/tls.crt"
    VAULT_CLIENT_KEY: "${local.vault_cert_path}/tls.key"
    GOOGLE_APPLICATION_CREDENTIALS: "/vault/kms/${local.sa_secert_key_name}"
    GOOGLE_REGION: "${local.key_region}"
    GOOGLE_PROJECT: "${local.key_project}"
  postStart:
    - /bin/sh
    - -c
    - /vault/scripts/${local.vault_init_script_file}
EOF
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
    "${local.sa_secert_key_name}" = base64decode(module.sa.key.private_key)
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

# Deploy grafana dashboard
resource "kubernetes_config_map" "dashboards" {
  metadata {
    namespace = local.namespace
    name = "vault-dashboards"
    labels = {
      "${data.terraform_remote_state.prom_stack.outputs.grafana_dashboard_label_key}" = "${data.terraform_remote_state.prom_stack.outputs.grafana_dashboard_label_value}"
    }
  }
  data = {
    "vault.json" = file("${path.module}/dashboard/main.json")
  }
}
