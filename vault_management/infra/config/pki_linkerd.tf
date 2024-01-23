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

# Create Intermediate PKI backend
resource "vault_mount" "pki_intermediate_linkerd" {
  type                      =  vault_mount.pki_linkerd.type
  path                      = "pki-intermediate-linkerd"
  description               = "Linkerd Intermediate PKI for Kubert"
  default_lease_ttl_seconds = var.pki_linkerd_int_ttl_seconds
  max_lease_ttl_seconds     = var.pki_linkerd_int_max_ttl_seconds
}

# Create Linkerd root cert
resource "vault_pki_secret_backend_root_cert" "root_cert_linkerd" {
  backend               = vault_mount.pki_linkerd.path
  type                  = "internal"
  common_name           = "root.${local.namespace}.cluster.local"
  permitted_dns_domains = ["root.${local.namespace}.cluster.local"]
  exclude_cn_from_sans  = true
  ttl                   = var.pki_linkerd_max_ttl_seconds
  format                = "pem"
  private_key_format    = "der"
  key_type              = var.pki_linkerd_key_type
  key_bits              = var.pki_linkerd_key_bits
  ou                    = var.cert_ou
  organization          = var.cert_organization
  country               = var.cert_country
  locality              = var.cert_locality
  province              = var.cert_province
  issuer_name           = "kubert-linkerd-root"
}

# Request Intermedieate Cert from Int PKI backend
resource "vault_pki_secret_backend_intermediate_cert_request" "int_cert_request_linkerd" {
  backend              = vault_mount.pki_intermediate_linkerd.path
  type                 = vault_pki_secret_backend_root_cert.root_cert_linkerd.type
  common_name          = "Kubert Linkerd Intermediate CA"
  private_key_format   = "der"
  format               = "pem"
  key_type             = var.pki_linkerd_key_type
  key_bits             = var.pki_linkerd_key_bits
  exclude_cn_from_sans = true
  ou                   = var.cert_ou
  organization         = var.cert_organization
  country              = var.cert_country
  locality             = var.cert_locality
  province             = var.cert_province
}

# Create Intermediate Cert signed with Root CA cert
resource "vault_pki_secret_backend_root_sign_intermediate" "sign_int_linkerd" {
  backend              = vault_mount.pki_linkerd.path
  csr                  = vault_pki_secret_backend_intermediate_cert_request.int_cert_request_linkerd.csr
  common_name          = "identity.${local.namespace}.cluster.local"
  permitted_dns_domains = ["identity.${local.namespace}.cluster.local"]
  ttl                  = var.pki_linkerd_int_ttl_seconds
  format               = "pem"
  exclude_cn_from_sans = true
  ou                   = var.cert_ou
  organization         = var.cert_organization
  country              = var.cert_country
  locality             = var.cert_locality
  province             = var.cert_province
}

# Submit the signed CA cert to PKI intermediate backend
resource "vault_pki_secret_backend_intermediate_set_signed" "intermediate_linkerd" {
  depends_on  = [vault_pki_secret_backend_root_sign_intermediate.sign_int_linkerd]
  backend     = vault_mount.pki_intermediate_linkerd.path
  certificate = vault_pki_secret_backend_root_sign_intermediate.sign_int_linkerd.certificate
}
