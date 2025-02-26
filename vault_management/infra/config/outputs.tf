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

output "kv_keycloak_admin_cred" {
  value = local.kv_keycloak_admin_name
  description = "Name of the Keycloak Admin credentials in KV secret engine."
}

output "kv_grafana_admin_cred" {
  value = local.kv_grafana_admin_name
  description = "Name of the Grafana Admin credentials in KV secret engine."
}

output "kv_langflow_admin_cred" {
  value = local.kv_langflow_admin_name
  description = "Name of the Langflow Admin credentials in KV secret engine."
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

output "kv_path_lobechat_openai_key" {
  value = var.kv_lobechat_openai_api_key
  description = "KV secret engine path for Lobe chat OpenAi API Key."
}

output "kv_lobechat_anthropic_api_key" {
  value = var.kv_lobechat_anthropic_api_key
  description = "KV secret engine path for Lobe chat Anthropic API Key."
}

output "kv_lobechat_admin_cred" {
  value = var.kv_lobechat_access_key
  description = "Name of the Lobe chat access key in KV secret engine."
}

output "pki_database_sso_service_name" {
  value = var.pki_database_sso_service_name
  description = "Database SSO service name"
}

output "vault_pki_database_sso_issuer_role_path" {
  value = "${vault_mount.pki_intermediate_databases.path}/issuer/${vault_pki_secret_backend_issuer.intermediate_database.issuer_ref}/issue/${vault_pki_secret_backend_role.intermediate_database_sso_role.name}"
  description = "PKI database SSO intermediate certificate issuer role REST path."
}

output "pki_database_langflow_service_name" {
  value = var.pki_database_langflow_service_name
  description = "Database Langflow service name"
}

output "vault_pki_database_langflow_issuer_role_path" {
  value = "${vault_mount.pki_intermediate_databases.path}/issuer/${vault_pki_secret_backend_issuer.intermediate_database.issuer_ref}/issue/${vault_pki_secret_backend_role.intermediate_database_langflow_role.name}"
  description = "PKI database Langflow intermediate certificate issuer role REST path."
}

output "vault_database_sso_keycloak_static_role_path" {
  value = var.configure_sso_database ? module.conditional_output_sso[0].vault_database_static_role_path : null
  description = "Database Keycloak static role REST path."
}
output "vault_database_sso_metrics_static_role_path" {
  value = var.configure_sso_database ? module.conditional_output_sso[0].vault_database_metrics_static_role_path : null
  description = "Database Metrics static role REST path."
}

output "kv_path_google_oauth" {
  value = var.google_oauth_client_path
  description = "KV secret engine path for Google Oauth credentials."
}

output "vault_database_langflow_ide_static_role_path" {
  value = var.configure_langflow_database ? module.conditional_output_langflow[0].vault_database_static_role_path : null
  description = "Database Langflow IDE static role REST path."
}
output "vault_database_langflow_metrics_static_role_path" {
  value = var.configure_langflow_database ? module.conditional_output_langflow[0].vault_database_metrics_static_role_path : null
  description = "Database Langflow Metrics static role REST path."
}
