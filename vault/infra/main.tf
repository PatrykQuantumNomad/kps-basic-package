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

  values_config = <<EOF
server:
  ha:
    raft:
      config: |
          ui = false

          listener "tcp" {
            tls_disable = 0
            address = "[::]:8200"
            cluster_address = "[::]:8201"

            tls_cert_file      = "/vault/certs/${var.vault_server_cert_secret_name}/tls.crt"
            tls_key_file       = "/vault/certs/${var.vault_server_cert_secret_name}/tls.key"

            tls_require_and_verify_client_cert = "true"
            tls_client_ca_file = "/vault/certs/${var.vault_server_cert_secret_name}/ca.crt"

            # Enable unauthenticated metrics access
            telemetry {
              unauthenticated_metrics_access = "true"
            }
          }

          storage "raft" {
            path = "${var.vault_data_mount_path}"
          }

          service_registration "kubernetes" {}

          seal "gcpckms" {
              credentials = "/vault/kms/${local.sa_secret_name}/${local.sa_secert_key_name}"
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
  volumeMounts:
    - name: "certs"
      readOnly: true
      mounthPath: "/vault/certs"
    - name: "kms"
      readOnly: true
      mounthPath: "/vault/kms"
  extraEnvironmentVars:
    VAULT_CACERT: "/vault/certs/${var.vault_server_cert_secret_name}/ca.crt"
    GOOGLE_APPLICATION_CREDENTIALS: "/vault/kms/${local.sa_secret_name}/${local.sa_secert_key_name}"
    GOOGLE_REGION: "${local.key_region}"
    GOOGLE_PROJECT: "${local.key_project}"
EOF
}

# Create service account for KMS access
module "sa" {
  source            = "../../../../../../modules/iam_service_account"
  project_id        = var.project_id
  name              = var.vault_service_account_name
  generate_key      = true
}

# Bind SA to KMS key ring
resource "google_kms_key_ring_iam_binding" "kms" {
  key_ring_id = data.terraform_remote_state.kms.outputs.keyring.id
  role        = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  members     = ["serviceAccount:${module.sa.email}"]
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

# Deploy Vault chart
data "helm_template" "vault" {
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
    value = "debug"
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

  # Audit data storage
  set {
    name  = "server.auditStorage.size"
    value = "10Gi"
  }
  set {
    name  = "server.auditStorage.storageClass"
    value = data.terraform_remote_state.gke_man.outputs.storageclass_standard_retain_wait
  }

  # set injector namespace selector
  set {
    name  = "injector.namespaceSelector.matchLabels.${var.vault_injector_namespace_label_selector.key}"
    value = var.vault_injector_namespace_label_selector.value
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

}


resource "local_file" "vault_manifests" {
  for_each = data.helm_template.vault.manifests

  filename = "./${each.key}"
  content  = each.value
}
