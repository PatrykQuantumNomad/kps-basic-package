output "vault_database_sso_keycloak_static_role_path" {
  value = var.vault_database_sso_keycloak_static_role_path_rest
  description = "Database Keycloak static role REST path."
}

output "vault_database_sso_metrics_static_role_path" {
  value = var.vault_database_sso_metrics_static_role_path_rest
  description = "Database Metrics static role REST path."
}
