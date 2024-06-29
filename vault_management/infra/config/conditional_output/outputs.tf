output "vault_pki_database_sso_issuer_role_path" {
  value = var.vault_pki_database_sso_issuer_role_path_rest
  description = "PKI database SSO intermediate certificate issuer role REST path."
}

output "pki_database_sso_service_name" {
  value = var.pki_database_sso_service_name
  description = "Database SSO service name"
}

output "vault_database_sso_keycloak_static_role_path" {
  value = var.vault_database_sso_keycloak_static_role_path_rest
  description = "Database Keycloak static role REST path."
}

output "vault_database_sso_metrics_static_role_path" {
  value = var.vault_database_sso_metrics_static_role_path_rest
  description = "Database Metrics static role REST path."
}
