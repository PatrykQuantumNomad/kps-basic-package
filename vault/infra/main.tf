/**
 * Main resources for Vault deployment.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

locals {
  external_dns_secret_name = "external-dns-sa"
  external_dns_secert_key_name = "credentials.json"
}

# Create service account for Cloud DNS access
module "dns_sa" {
  source            = "../../../../../../modules/iam_service_account"
  project_id        = var.project_id
  name              = var.external_service_account_name
  generate_key      = true
  iam_project_roles = {
    "${var.project_id}" = ["roles/dns.admin"]
  }
}

# Save the SA key into kubernetes secret
resource "kubernetes_secret" "sa" {
  metadata {
    name      = local.external_dns_secret_name
    namespace = data.terraform_remote_state.gke_man.outputs.kubert_ingress_namespace
  }
  data = {
    "${local.external_dns_secert_key_name}" = base64decode(module.dns_sa.key.private_key)
  }
}


# create service account for Auto Unseal access
resource "google_service_account" "service-account" {
  account_id   = var.gcp_service_account_id
  display_name = var.gcp_service_account_display_name
  description  = var.gcp_service_account_description
  project      = data.terraform_remote_state.config.outputs.gcp_project_id
}

# Add custom Vault IAM role to the service account
resource "google_project_iam_member" "vault-iam" {
  project = data.terraform_remote_state.config.outputs.gcp_project_id
  role    = "projects/tcinc-dev/roles/VaultRole"
  member  = "serviceAccount:${google_service_account.service-account.email}"
}

# Create key for service account
resource "google_service_account_key" "service-account-key" {
  service_account_id = google_service_account.service-account.name
}

# Save the key into kubernetes secret
resource "kubernetes_secret" "google-application-credentials" {
  metadata {
    name      = var.service_account_secret_name
    namespace = data.kubernetes_namespace.security.metadata.0.name
  }
  data = {
    "${var.service_account_secret_key}" = base64decode(google_service_account_key.service-account-key.private_key)
  }
}

# Create KMS key - Using 30 days rotation period
resource "google_kms_crypto_key" "vault-crypto-key" {
  name            = var.kms_key_name
  key_ring        = data.google_kms_key_ring.key_ring.id
  purpose         = "ENCRYPT_DECRYPT"
  rotation_period = "2592000s"

  lifecycle {
    prevent_destroy = true
  }
}



locals {
  # Assuming 8501 is the consul client TLS port
  values_config = <<EOF
server:
  ha:
    config: |
      ui = ${var.enable_ui}

      listener "tcp" {
        address         = "[::]:8200"
        cluster_address = "[::]:8201"
        tls_cert_file      = "/vault/userconfig/${var.vault_server_cert_secret_name}/tls.crt"
        tls_key_file       = "/vault/userconfig/${var.vault_server_cert_secret_name}/tls.key"
        tls_client_ca_file = "/vault/userconfig/${var.vault_server_cert_secret_name}/ca.crt"
      }

      storage "consul" {
        path = "vault/"
        address = "HOST_IP:8501"
        scheme = "https"
        tls_cert_file = "/vault/userconfig/${data.kubernetes_secret.consul-cert.metadata.0.name}/tls.crt"
        tls_key_file  = "/vault/userconfig/${data.kubernetes_secret.consul-cert.metadata.0.name}/tls.key"
        tls_ca_file   = "/vault/userconfig/${data.kubernetes_secret.consul-cert.metadata.0.name}/ca.crt"
      }

      telemetry {
        prometheus_retention_time = "6h"
        disable_hostname = true
      }

      service_registration "kubernetes" {}

      seal "gcpckms" {
        credentials = "/vault/userconfig/${kubernetes_secret.google-application-credentials.metadata.0.name}/${var.service_account_secret_key}"
        project     = "${data.terraform_remote_state.config.outputs.gcp_project_id}"
        region      = "${data.terraform_remote_state.config.outputs.gcp_region}"
        key_ring    = "${var.kms_key_ring}"
        crypto_key  = "${var.kms_key_name}"
      }

      log_level = "Debug"
EOF
  csi_resources = { "csi" : var.csi_resources }

  ingress = <<EOF
server:
  ingress:
    annotations:
      kubernetes.io/ingress.class: nginx
      external-dns.alpha.kubernetes.io/hostname: ${var.vault_url_ingress}.
      cert-manager.io/cluster-issuer: ${data.terraform_remote_state.cert-manager.outputs.cluster_issuer_letsencrypt_name}
      nginx.ingress.kubernetes.io/limit-rps: "10"
      nginx.ingress.kubernetes.io/enable-cors: "true"
      nginx.ingress.kubernetes.io/cors-allow-methods: "*"
      nginx.ingress.kubernetes.io/cors-allow-origin: "https://${var.vault_url_ingress}"
      nginx.ingress.kubernetes.io/cors-allow-credentials: "true"
      nginx.ingress.kubernetes.io/backend-protocol: "HTTPS"
      nginx.ingress.kubernetes.io/configuration-snippet: |
        more_clear_headers "Server";
        more_clear_headers "X-Powered-By";
        more_set_headers "X-Frame-Options SAMEORIGIN";
        more_set_headers "X-Xss-Protection: 1; mode=block";
        more_set_headers "X-Content-Type-Options: nosniff";
        more_set_headers "X-Permitted-Cross-Domain-Policies: none";
        more_set_headers "Referrer-Policy: no-referrer";
        more_set_headers "Content-Security-Policy: img-src 'self' data:; font-src 'self' data:; script-src 'unsafe-inline' 'self'; style-src 'unsafe-inline' 'self'; default-src https://${var.vault_url_ingress}";
        more_set_headers "Permissions-Policy: accelerometer=(),autoplay=(),camera=(),display-capture=(),document-domain=(),encrypted-media=(),fullscreen=(),geolocation=(),gyroscope=(),magnetometer=(),microphone=(),midi=(),payment=(),picture-in-picture=(),publickey-credentials-get=(),screen-wake-lock=(),sync-xhr=(self),usb=(),web-share=(self),xr-spatial-tracking=()";
    hosts:
      - host: ${var.vault_url_ingress}
    tls:
      - secretName: vault-ingress-tls
        hosts:
        - ${var.vault_url_ingress}
EOF
}

# Deploy Vault chart
resource "helm_release" "vault" {
  repository       = "oci://registry-1.docker.io/bitnamicharts"
  chart            = "vault"

  name             = var.chart_release_name
  version          = var.chart_version
  namespace        = data.terraform_remote_state.gke_man.outputs.kubert_security_namespace

  # helm values
  values = [
    "${file("values.yaml")}",
    yamlencode({server={resources=var.server_resources}}),
  ]

}
