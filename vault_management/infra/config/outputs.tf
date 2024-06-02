/*
 * Outputs for Vault configuration.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

output "vault_kubernetes_path" {
  description = "Vault Kubernetes auth mount path."
  value = vault_auth_backend.kubernetes.path
}

output "generic_kubernetes_vault_auth_role_name" {
  value       = vault_kubernetes_auth_backend_role.kube_role_config.role_name
  description = "Name of Vault Kubernetes Auth role."
}

output "vault_kv_2_path" {
  value       = vault_mount.kv_v2.path
  description = "Vault Key/Value 2 path."
}

output "vault_pki_database_sso_issuer_role_path" {
  value = "${vault_mount.pki_intermediate_databases.path}/issuer/${vault_pki_secret_backend_issuer.intermediate_database.issuer_ref}/issue/${vault_pki_secret_backend_role.intermediate_database_sso_role.name}"
  description = "PKI database SSO intermediate certificate issuer role REST path."
}

output "pki_database_sso_service_name" {
  value = var.pki_database_sso_service_name
  description = "Database SSO service name"
}

output "vault_database_sso_keycloak_static_role_path" {
  value = "${vault_mount.database.path}/static-creds/${vault_database_secret_backend_static_role.postgresql_sso_keycloak.name}"
  description = "Database Keycloak static role REST path."
}

output "vault_database_sso_metrics_static_role_path" {
  value = "${vault_mount.database.path}/static-creds/${vault_database_secret_backend_static_role.postgresql_sso_metrics.name}"
  description = "Database Metrics static role REST path."
}

output "kv_keycloak_admin_cred" {
  value = local.kv_keycloak_admin_name
  description = "Name of the Keycloak Admin credentials in KV secret engine."
}

output "kv_grafana_admin_cred" {
  value = local.kv_grafana_admin_name
  description = "Name of the Grafana Admin credentials in KV secret engine."
}

output "kv_path_slack_webhook_info" {
  value = var.kv_slack_api_info
  description = "KV secret engine path for Slack webhook INFO."
}
output "kv_path_slack_webhook_warning" {
  value = var.kv_slack_api_warning
  description = "KV secret engine path for Slack webhook WARNING."
}
output "kv_path_slack_webhook_critical" {
  value = var.kv_slack_api_critical
  description = "KV secret engine path for Slack webhook CRITICAL."
}

output "kv_path_lobchat_openai_key" {
  value = var.kv_lobchat_openai_api_key
  description = "KV secret engine path for Lobchat OpenAi API Key."
}

output "kv_lobchat_admin_cred" {
  value = var.kv_lobchat_access_key
  description = "Name of the Lobchat access key in KV secret engine."
}
