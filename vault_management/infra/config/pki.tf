/**
 * PKI resources for Vault config.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {
  namespace_sso = data.terraform_remote_state.gke_man.outputs.kubert_sso_namespace
}

# Create Linkerd root PKI backend
resource "vault_mount" "pki" {
  type                      = "pki"
  path                      = "pki-root"
  description               = "Self signed Vault Root CA for Kubert"
  default_lease_ttl_seconds = var.pki_ttl_seconds
  max_lease_ttl_seconds     = var.pki_max_ttl_seconds
}

# Create Intermediate PKI backend
resource "vault_mount" "pki_intermediate_databases" {
  type                      =  vault_mount.pki.type
  path                      = "pki-intermediate-databases"
  description               = "Databases intermediate CA for Kubert"
  default_lease_ttl_seconds = var.pki_database_ttl_seconds
  max_lease_ttl_seconds     = var.pki_database_max_ttl_seconds
}

# Create Kubert root cert
resource "vault_pki_secret_backend_root_cert" "root_cert" {
  backend               = vault_mount.pki.path
  type                  = "internal"
  common_name           = "Kubert Root Certificate"
  exclude_cn_from_sans  = true
  ttl                   = var.pki_max_ttl_seconds
  format                = "pem"
  private_key_format    = "der"
  key_type              = var.pki_key_type
  key_bits              = var.pki_key_bits
  ou                    = var.cert_ou
  organization          = var.cert_organization
  country               = var.cert_country
  locality              = var.cert_locality
  province              = var.cert_province
  issuer_name           = "kubert-root-issuer"
}

# vault root pki urls
resource "vault_pki_secret_backend_config_urls" "pkirootca" {
  backend                 = vault_mount.pki.path
  issuing_certificates    = ["${data.terraform_remote_state.vault.outputs.vault_url}/v1/${vault_mount.pki.path}/ca"]
  crl_distribution_points = ["${data.terraform_remote_state.vault.outputs.vault_url}/v1/${vault_mount.pki.path}/crl"]
}


# Request Intermedieate Cert from Int PKI backend
resource "vault_pki_secret_backend_intermediate_cert_request" "cert_request_database" {
  backend              = vault_mount.pki_intermediate_databases.path
  type                 = vault_pki_secret_backend_root_cert.root_cert.type
  common_name          = "Kubert Database Intermediate Certificate"
  private_key_format   = "der"
  format               = "pem"
  key_type             = var.pki_key_type
  key_bits             = var.pki_key_bits
  exclude_cn_from_sans = true
  ou                   = var.cert_ou
  organization         = var.cert_organization
  country              = var.cert_country
  locality             = var.cert_locality
  province             = var.cert_province
}

# Create Intermediate Cert signed with Root CA cert
resource "vault_pki_secret_backend_root_sign_intermediate" "sign_database" {
  backend              = vault_mount.pki.path
  csr                  = vault_pki_secret_backend_intermediate_cert_request.cert_request_database.csr
  common_name          = vault_pki_secret_backend_intermediate_cert_request.cert_request_database.common_name
  ttl                  = var.pki_database_ttl_seconds
  format               = "pem"
  exclude_cn_from_sans = true
  ou                   = var.cert_ou
  organization         = var.cert_organization
  country              = var.cert_country
  locality             = var.cert_locality
  province             = var.cert_province
}

# Submit the signed CA cert to PKI intermediate backend
resource "vault_pki_secret_backend_intermediate_set_signed" "intermediate_database" {
  backend     = vault_mount.pki_intermediate_databases.path
  certificate = vault_pki_secret_backend_root_sign_intermediate.sign_database.certificate_bundle
}

# intermediate  pki urls
resource "vault_pki_secret_backend_config_urls" "pki" {
  backend                 = vault_mount.pki_intermediate_databases.path
  issuing_certificates    = ["${data.terraform_remote_state.vault.outputs.vault_url}/v1/${vault_mount.pki_intermediate_databases.path}/ca"]
  crl_distribution_points = ["${data.terraform_remote_state.vault.outputs.vault_url}/v1/${vault_mount.pki_intermediate_databases.path}/crl"]
}

# manage the intermediate database issuer
resource "vault_pki_secret_backend_issuer" "intermediate_database" {
  backend     = vault_mount.pki_intermediate_databases.path
  issuer_ref  = vault_pki_secret_backend_intermediate_set_signed.intermediate_database.imported_issuers[0]
  issuer_name = "kubert-intermediate-database-issuer"
}

resource "vault_pki_secret_backend_role" "intermediate_database_sso_role" {
  backend          = vault_mount.pki_intermediate_databases.path
  issuer_ref       = vault_pki_secret_backend_issuer.intermediate_database.issuer_ref
  name             = var.pki_database_sso_cert_role
  ou               = [var.cert_ou]
  organization     = [var.cert_organization]
  country          = [var.cert_country]
  locality         = [var.cert_locality]
  province         = [var.cert_province]
  ttl              = var.pki_database_ttl_seconds
  max_ttl          = var.pki_database_max_ttl_seconds
  key_type         = var.pki_database_key_type
  key_bits         = var.pki_database_key_bits
  key_usage        = ["DigitalSignature", "KeyAgreement", "KeyEncipherment"]
  allow_localhost             = true
  allow_bare_domains          = true
  allow_subdomains            = true
  allow_glob_domains          = false
  allow_any_name              = false
  enforce_hostnames           = false
  allow_ip_sans               = true
  allow_wildcard_certificates = true
  allowed_domains             = [
      format("%s",var.pki_database_sso_service_name),
      format("*.%s.%s.svc.cluster.local", var.pki_database_sso_service_name,local.namespace_sso),
      format("%s.%s.svc.cluster.local", var.pki_database_sso_service_name,local.namespace_sso),
      format("*.%s-hl.%s.svc.cluster.local", var.pki_database_sso_service_name,local.namespace_sso),
      format("%s-hl.%s.svc.cluster.local", var.pki_database_sso_service_name,local.namespace_sso)
  ]
  server_flag                 = true
  client_flag                 = false
}
