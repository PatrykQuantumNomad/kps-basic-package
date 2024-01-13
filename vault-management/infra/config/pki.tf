/**
 * PKI resources for Vault config.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

# Create root PKI backend
resource "vault_mount" "pki" {
  type                      = "pki"
  path                      = "pki-root"
  description               = "Root PKI for Kubert"
  default_lease_ttl_seconds = var.pki_ttl_seconds
  max_lease_ttl_seconds     = var.pki_max_ttl_seconds
}


# Create Root CA Cert
resource "vault_pki_secret_backend_root_cert" "root_cert" {
  backend              = vault_mount.pki.path
  type                 = "internal"
  common_name          = "Kubert Root CA"
  ttl                  = var.pki_max_ttl_seconds
  format               = "pem"
  private_key_format   = var.pki_private_key_format
  key_type             = var.pki_key_type
  key_bits             = var.pki_key_bits
  exclude_cn_from_sans = true
  ou                   = var.cert_ou
  organization         = var.cert_organization
  country              = var.cert_country
  locality             = var.cert_locality
  province             = var.cert_province
  issuer_name          = "kubert-root"
}

resource "vault_pki_secret_backend_issuer" "root_cert" {
  backend                        = vault_mount.pki.path
  issuer_ref                     = vault_pki_secret_backend_root_cert.root_cert.issuer_id
  issuer_name                    = vault_pki_secret_backend_root_cert.root_cert.issuer_name
  revocation_signature_algorithm = "SHA256WithRSA"
}

resource "vault_pki_secret_backend_role" "role" {
  backend          = vault_mount.pki.path
  name             = var.pki_root_cert_role
  ttl              = var.pki_ttl_seconds
  allow_ip_sans    = true
  key_type         = var.pki_key_type
  key_bits         = var.pki_key_bits
  allow_subdomains = true
  allow_any_name   = true
}

resource "vault_pki_secret_backend_config_urls" "config_urls" {
  backend = vault_mount.pki.path
  issuing_certificates    = ["${data.terraform_remote_state.vault.outputs.vault_url}/v1/pki/ca"]
  crl_distribution_points = ["${data.terraform_remote_state.vault.outputs.vault_url}/v1/pki/crl"]
}

# Create Intermediate PKI backend
resource "vault_mount" "pki_intermediate" {
  depends_on                = [vault_mount.pki]
  type                      = "pki"
  path                      = "pki-intermediate"
  description               = "Intermediate PKI for Kubert"
  default_lease_ttl_seconds = var.pki_int_ttl_seconds
  max_lease_ttl_seconds     = var.pki_int_max_ttl_seconds
}

# Request Intermedieate Cert from Int PKI backend
resource "vault_pki_secret_backend_intermediate_cert_request" "int_cert_request" {
  depends_on           = [vault_pki_secret_backend_root_cert.root_cert]
  backend              = vault_mount.pki_intermediate.path
  type                 = "internal"
  common_name          = "Kubert Intermediate CA"
  private_key_format   = var.pki_private_key_format
  key_type             = var.pki_key_type
  key_bits             = var.pki_key_bits
  format               = "pem"
  exclude_cn_from_sans = true
  ou                   = var.cert_ou
  organization         = var.cert_organization
  country              = var.cert_country
  locality             = var.cert_locality
  province             = var.cert_province
}

# Sign the Intermediate Cert with Root CA cert
resource "vault_pki_secret_backend_root_sign_intermediate" "sign_int" {
  depends_on           = [vault_pki_secret_backend_intermediate_cert_request.int_cert_request]
  backend              = vault_mount.pki.path
  csr                  = vault_pki_secret_backend_intermediate_cert_request.int_cert_request.csr
  common_name          = "Kubert Intermediate CA"
  ttl                  = var.pki_int_ttl_seconds
  format               = "pem_bundle"
  exclude_cn_from_sans = true
  ou                   = var.cert_ou
  organization         = var.cert_organization
  country              = var.cert_country
  locality             = var.cert_locality
  province             = var.cert_province
  issuer_ref  = vault_pki_secret_backend_root_cert.root_cert.issuer_id
}

# Submit the signed CA cert to INT PKI int backend
resource "vault_pki_secret_backend_intermediate_set_signed" "intermediate" {
  depends_on  = [vault_pki_secret_backend_root_sign_intermediate.sign_int]
  backend     = vault_mount.pki_intermediate.path
  certificate = vault_pki_secret_backend_root_sign_intermediate.sign_int.certificate
}

# Configure issuing endpoint and CRL endpoint for PKI INT
resource "vault_pki_secret_backend_config_urls" "config_urls_int" {
  depends_on              = [vault_pki_secret_backend_intermediate_set_signed.intermediate]
  backend                 = vault_mount.pki_intermediate.path
  issuing_certificates    = ["${data.terraform_remote_state.vault.outputs.vault_url}/v1/pki/ca"]
  crl_distribution_points = ["${data.terraform_remote_state.vault.outputs.vault_url}/v1/pki/crl"]
}

# manage the issuer created for the set signed
resource "vault_pki_secret_backend_issuer" "intermediate" {
  backend     = vault_mount.pki_intermediate.path
  issuer_ref  = vault_pki_secret_backend_intermediate_set_signed.intermediate.imported_issuers[0]
  issuer_name = "kubert-intermediate"
}

resource "vault_pki_secret_backend_role" "intermediate_role" {
  backend          = vault_mount.pki_intermediate.path
  issuer_ref       = vault_pki_secret_backend_issuer.intermediate.issuer_ref
  name             = var.pki_int_cert_role
  ttl              = var.pki_int_ttl_seconds
  max_ttl          = var.pki_int_max_ttl_seconds
  allow_ip_sans    = true
  key_type         = var.pki_key_type
  key_bits         = var.pki_key_bits
  allow_subdomains = true
}
