/**
 * Terraform configuration for setting up PKI (Public Key Infrastructure) in Vault.
 *
 * This setup creates and manages a root CA (Certificate Authority) and an intermediate CA
 * specifically for database connections within a Kubernetes environment named Kubert.
 *
 * The configuration includes the creation of CAs, issuing certificates, and setting up roles
 * for certificate issuance with specific constraints and configurations tailored for the database
 * and SSO (Single Sign-On) service.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {
  # Fetch namespace for SSO from Terraform remote state
  namespace_sso = data.terraform_remote_state.gke_man_after.outputs.kubert_sso_namespace
  # Fetch namespace for Langflow
  namespace_langflow = data.terraform_remote_state.gke_man_after.outputs.kubert_langflow_namespace
}

# Create a null resource to use as a trigger for recreation
resource "null_resource" "pki_recreation_trigger" {
  triggers = {
    recreation_id = var.pki_recreation_id
  }
}

# Create the root PKI backend on Vault for issuing root certificates
resource "vault_mount" "pki" {
  type                      = "pki"
  path                      = "pki-root"
  description               = "Self signed Vault Root CA for Kubert"
  default_lease_ttl_seconds = var.pki_ttl_seconds
  max_lease_ttl_seconds     = var.pki_max_ttl_seconds
}

# Create an intermediate PKI backend on Vault for database certificates
resource "vault_mount" "pki_intermediate_databases" {
  type                      =  vault_mount.pki.type
  path                      = "pki-intermediate-databases"
  description               = "Databases intermediate CA for Kubert"
  default_lease_ttl_seconds = var.pki_database_ttl_seconds
  max_lease_ttl_seconds     = var.pki_database_max_ttl_seconds
}

# Generate the root certificate for the PKI
resource "vault_pki_secret_backend_root_cert" "root_cert" {
  backend               = vault_mount.pki.path
  type                  = "internal"
  common_name           = "Kubert Root Certificate"
  exclude_cn_from_sans  = true # Exclude the CN from the SANs to avoid conflicts
  ttl                   = var.pki_max_ttl_seconds # TTL for the root certificate
  format                = "pem"
  private_key_format    = "der"
  key_type              = var.pki_key_type
  key_bits              = var.pki_key_bits
  ou                    = var.cert_ou # Organizational Unit
  organization          = var.cert_organization
  country               = var.cert_country
  locality              = var.cert_locality
  province              = var.cert_province
  issuer_name           = "kubert-root-issuer" # Issuer name for identification

  # Add lifecycle block to force recreation when trigger changes
  lifecycle {
    replace_triggered_by = [
      null_resource.pki_recreation_trigger.id
    ]
  }
}

# Configuration of URLs for the root CA
resource "vault_pki_secret_backend_config_urls" "pkirootca" {
  backend                 = vault_mount.pki.path
  issuing_certificates    = ["${data.terraform_remote_state.vault.outputs.vault_url}/v1/${vault_mount.pki.path}/ca"]
  crl_distribution_points = ["${data.terraform_remote_state.vault.outputs.vault_url}/v1/${vault_mount.pki.path}/crl"]
}


# Request an intermediate certificate for the databases from the intermediate PKI backend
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

  # Add lifecycle block to force recreation when trigger changes
  lifecycle {
    replace_triggered_by = [
      null_resource.pki_recreation_trigger.id
    ]
  }
}

# Sign the intermediate certificate with the root CA
resource "vault_pki_secret_backend_root_sign_intermediate" "sign_database" {
  backend              = vault_mount.pki.path
  csr                  = vault_pki_secret_backend_intermediate_cert_request.cert_request_database.csr
  common_name          = vault_pki_secret_backend_intermediate_cert_request.cert_request_database.common_name
  ttl                  = var.pki_intermediate_cert_signed_ttl_seconds # TTL for the signed intermediate certificate
  format               = "pem"
  exclude_cn_from_sans = true
  ou                   = var.cert_ou
  organization         = var.cert_organization
  country              = var.cert_country
  locality             = var.cert_locality
  province             = var.cert_province

  # Add lifecycle block to force recreation when trigger changes
  lifecycle {
    replace_triggered_by = [
      null_resource.pki_recreation_trigger.id
    ]
  }
}

# Submit the signed intermediate CA certificate back to the intermediate backend
resource "vault_pki_secret_backend_intermediate_set_signed" "intermediate_database" {
  backend     = vault_mount.pki_intermediate_databases.path
  certificate = vault_pki_secret_backend_root_sign_intermediate.sign_database.certificate_bundle

  # Add lifecycle block to force recreation when trigger changes
  lifecycle {
    replace_triggered_by = [
      null_resource.pki_recreation_trigger.id
    ]
  }
}

# Configure URLs for the intermediate PKI backend
resource "vault_pki_secret_backend_config_urls" "pki" {
  backend                 = vault_mount.pki_intermediate_databases.path
  issuing_certificates    = ["${data.terraform_remote_state.vault.outputs.vault_url}/v1/${vault_mount.pki_intermediate_databases.path}/ca"]
  crl_distribution_points = ["${data.terraform_remote_state.vault.outputs.vault_url}/v1/${vault_mount.pki_intermediate_databases.path}/crl"]
}

# Establish the intermediate database issuer within the intermediate backend
resource "vault_pki_secret_backend_issuer" "intermediate_database" {
  backend     = vault_mount.pki_intermediate_databases.path
  issuer_ref  = vault_pki_secret_backend_intermediate_set_signed.intermediate_database.imported_issuers[0]
  issuer_name = "kubert-intermediate-database-issuer"

  # Add lifecycle block to force recreation when trigger changes
  lifecycle {
    replace_triggered_by = [
      null_resource.pki_recreation_trigger.id
    ]
  }
}

# Configure a role for issuing database SSO certificates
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
  client_flag                 = true
}

# Configure a new role for issuing Langflow database certificates under the existing intermediate CA
resource "vault_pki_secret_backend_role" "intermediate_database_langflow_role" {
  backend          = vault_mount.pki_intermediate_databases.path
  issuer_ref       = vault_pki_secret_backend_issuer.intermediate_database.issuer_ref
  name             = var.pki_database_langflow_cert_role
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
      format("%s",var.pki_database_langflow_service_name), # Reusing the variable, ensure unique service name in variables.tf
      format("*.%s.%s.svc.cluster.local", var.pki_database_langflow_service_name,local.namespace_langflow), # Use namespace_langflow
      format("%s.%s.svc.cluster.local", var.pki_database_langflow_service_name,local.namespace_langflow), # Use namespace_langflow
      format("*.%s-hl.%s.svc.cluster.local", var.pki_database_langflow_service_name,local.namespace_langflow), # Use namespace_langflow
      format("%s-hl.%s.svc.cluster.local", var.pki_database_langflow_service_name,local.namespace_langflow) # Use namespace_langflow
  ]
  server_flag                 = true
  client_flag                 = true
}
