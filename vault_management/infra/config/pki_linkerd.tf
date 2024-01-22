/**
 * Linkerd PKI resources for Vault config.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

# Create Linkerd root PKI backend
resource "vault_mount" "pki_linkerd" {
  type                      = "pki"
  path                      = "pki-linkerd-root"
  description               = "Linkerd root PKI for Kubert"
  default_lease_ttl_seconds = var.pki_linkerd_ttl_seconds
  max_lease_ttl_seconds     = var.pki_linkerd_max_ttl_seconds
}


# Create Linkerd root cert
resource "vault_pki_secret_backend_root_cert" "root_cert_linkerd" {
  backend              = vault_mount.pki_linkerd.path
  type                 = "internal"
  common_name          = "root.${local.namespace}.cluster.local"
  ttl                  = var.pki_linkerd_max_ttl_seconds
  format               = "pem"
  private_key_format   = var.pki_linkerd_private_key_format
  key_type             = var.pki_linkerd_key_type
  key_bits             = var.pki_linkerd_key_bits
  exclude_cn_from_sans = true
  ou                   = var.cert_ou
  organization         = var.cert_organization
  country              = var.cert_country
  locality             = var.cert_locality
  province             = var.cert_province
  issuer_name          = "kubert-linkerd-root"
}

# Mange the lifecycle of root issuer
resource "vault_pki_secret_backend_issuer" "root_cert_linkerd" {
  backend                        = vault_mount.pki_linkerd.path
  issuer_ref                     = vault_pki_secret_backend_root_cert.root_cert_linkerd.issuer_id
  issuer_name                    = vault_pki_secret_backend_root_cert.root_cert_linkerd.issuer_name
}

# Create a role for the root linkerd PKI
resource "vault_pki_secret_backend_role" "role_linkerd" {
  backend          = vault_mount.pki_linkerd.path
  name             = var.pki_linkerd_root_cert_role
  ttl              = var.pki_linkerd_ttl_seconds
  allow_ip_sans    = true
  key_type         = var.pki_linkerd_key_type
  key_bits         = var.pki_linkerd_key_bits
  allow_subdomains = true
  allow_any_name   = true
}

# Configure root cert issuing endpoints
resource "vault_pki_secret_backend_config_urls" "root_config_urls_linkerd" {
  backend = vault_mount.pki_linkerd.path
  #issuing_certificates    = ["${data.terraform_remote_state.vault.outputs.vault_url}/v1/pki/ca"]
  #crl_distribution_points = ["${data.terraform_remote_state.vault.outputs.vault_url}/v1/pki/crl"]
}

# Create Intermediate PKI backend
resource "vault_mount" "pki_intermediate_linkerd" {
  depends_on                = [vault_mount.pki_linkerd]
  type                      = "pki"
  path                      = "pki-intermediate-linkerd"
  description               = "Linkerd Intermediate PKI for Kubert"
  default_lease_ttl_seconds = var.pki_linkerd_int_ttl_seconds
  max_lease_ttl_seconds     = var.pki_linkerd_int_max_ttl_seconds
}

# Request Intermedieate Cert from Int PKI backend
resource "vault_pki_secret_backend_intermediate_cert_request" "int_cert_request_linkerd" {
  depends_on           = [vault_pki_secret_backend_root_cert.root_cert_linkerd]
  backend              = vault_mount.pki_intermediate_linkerd.path
  type                 = "internal"
  common_name          = "Kubert Linkerd Intermediate CA"
  private_key_format   = var.pki_linkerd_private_key_format
  key_type             = var.pki_linkerd_key_type
  key_bits             = var.pki_linkerd_key_bits
  format               = "pem"
  exclude_cn_from_sans = true
  ou                   = var.cert_ou
  organization         = var.cert_organization
  country              = var.cert_country
  locality             = var.cert_locality
  province             = var.cert_province
}

# Sign the Intermediate Cert with Root CA cert
resource "vault_pki_secret_backend_root_sign_intermediate" "sign_int_linkerd" {
  depends_on           = [vault_pki_secret_backend_intermediate_cert_request.int_cert_request_linkerd]
  backend              = vault_mount.pki_linkerd.path
  csr                  = vault_pki_secret_backend_intermediate_cert_request.int_cert_request_linkerd.csr
  common_name          = "identity.${local.namespace}.cluster.local"
  ttl                  = var.pki_linkerd_int_ttl_seconds
  format               = "pem_bundle"
  exclude_cn_from_sans = true
  ou                   = var.cert_ou
  organization         = var.cert_organization
  country              = var.cert_country
  locality             = var.cert_locality
  province             = var.cert_province
  issuer_ref  = vault_pki_secret_backend_root_cert.root_cert_linkerd.issuer_id
}

# Submit the signed CA cert to INT PKI int backend
resource "vault_pki_secret_backend_intermediate_set_signed" "intermediate_linkerd" {
  depends_on  = [vault_pki_secret_backend_root_sign_intermediate.sign_int_linkerd]
  backend     = vault_mount.pki_intermediate_linkerd.path
  certificate = vault_pki_secret_backend_root_sign_intermediate.sign_int_linkerd.certificate
}

# Configure issuing endpoint and CRL endpoint for PKI INT
resource "vault_pki_secret_backend_config_urls" "int_config_urls_linkerd" {
  depends_on              = [vault_pki_secret_backend_intermediate_set_signed.intermediate_linkerd]
  backend                 = vault_mount.pki_intermediate_linkerd.path
  #issuing_certificates    = ["${data.terraform_remote_state.vault.outputs.vault_url}/v1/pki/ca"]
  #crl_distribution_points = ["${data.terraform_remote_state.vault.outputs.vault_url}/v1/pki/crl"]
}

# manage the issuer created for the set signed
resource "vault_pki_secret_backend_issuer" "intermediate_linkerd" {
  backend     = vault_mount.pki_intermediate_linkerd.path
  issuer_ref  = vault_pki_secret_backend_intermediate_set_signed.intermediate_linkerd.imported_issuers[0]
  issuer_name = "kubert-linkerd-intermediate"
}

resource "vault_pki_secret_backend_role" "intermediate_role_linkerd" {
  backend          = vault_mount.pki_intermediate_linkerd.path
  issuer_ref       = vault_pki_secret_backend_issuer.intermediate_linkerd.issuer_ref
  name             = var.pki_linkerd_int_cert_role
  ttl              = var.pki_linkerd_int_ttl_seconds
  max_ttl          = var.pki_linkerd_int_max_ttl_seconds
  allow_ip_sans    = true
  key_type         = var.pki_linkerd_key_type
  key_bits         = var.pki_linkerd_key_bits
  allow_subdomains = true
  allowed_domains = ["identity.${local.namespace}.cluster.local"]
}
