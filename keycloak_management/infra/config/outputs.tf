/*
    Copyright 2024 Translucent Computing Inc

    Outputs for managing Keycloak
*/

output "keycloak_ops_realm" {
  value       = var.realm_ops
  description = "Keycloak Ops realm name"
}

output "trusted_domain" {
  value       = var.hosted_domain
  description = "Keycloak domain trusted for Google provider."
}

output "client_grafana_role_admin" {
  value       = var.client_grafana_role_admin
  description = "Grafana Admin role name"
}

output "client_grafana_role_editor" {
  value       = var.client_grafana_role_editor
  description = "Grafana Editor role name"
}

output "client_grafana_role_viewer" {
  value       = var.client_grafana_role_viewer
  description = "Grafana Viewer role name"
}

output "client_grafana_vault_kv_path" {
  value       = var.client_grafana_vault_client_path
  description = "Grafana Vault KV path to credentials"
}

output "client_grafana_token_role_claim_name" {
  value       = var.client_grafana_role_claim_name
  description = "Grafana JSON JWT field for roles."
}

output "kc_client_client_id_key" {
  value = var.client_id_key
  description = "Keycloak client's client Id key"
}

output "kc_client_client_secret_key" {
  value = var.client_secret_key
  description = "Keycloak client's client secret key"
}

output "client_alertmanager_vault_kv_path" {
  value       = var.client_am_vault_client_path
  description = "Alertmanager Vault KV path to credentials"
}

output "client_alertmanager_client_id" {
  value       = var.client_am_client_id
  description = "AM Client ID"
}

output "client_alertmanager_role_admin" {
  value       = var.client_am_role_admin
  description = "AM Client Admin role"
}

# output "client_headlamp_vault_kv_path" {
#   value       = var.client_hl_vault_client_path
#   description = "Headlamp Vault KV path to credentials"
# }

# output "client_headlamp_client_id" {
#   value       = var.client_hl_client_id
#   description = "Headlamp Client ID"
# }

# output "client_headlamp_role_admin" {
#   value       = var.client_hl_role_admin
#   description = "Headlamp Client Admin role"
# }

output "client_lobechat_vault_kv_path" {
  value       = var.client_lc_vault_client_path
  description = "Lobechat Vault KV path to credentials"
}

output "client_lobechat_client_id" {
  value       = var.client_lc_client_id
  description = "Lobechat Client ID"
}

output "client_opencost_vault_kv_path" {
  value       = var.client_oc_vault_client_path
  description = "OpenCost Vault KV path to credentials"
}

output "client_opencost_client_id" {
  value       = var.client_oc_client_id
  description = "OpenCost Client ID"
}

output "client_opencost_role_admin" {
  value       = var.client_oc_role_admin
  description = "OpenCost Client Admin role"
}

output "kubert_assistant_opencost_role" {
  description = "Name of the Lobe Chat kubert-assistant-opencost role"
  value       = keycloak_role.kubert_assistant_opencost.name
}

output "kubert_assistant_popeye_role" {
  description = "Name of the Lobe Chat kubert-assistant-popeye role"
  value       = keycloak_role.kubert_assistant_popeye.name
}

output "kubert_assistant_helm_view_role" {
  description = "Name of the Lobe Chat kubert-assistant-helm-view role"
  value       = keycloak_role.kubert_assistant_helm_view.name
}

output "kubert_assistant_kubectl_view_role" {
  description = "Name of the Lobe Chat kubert-assistant-kubectl-view role"
  value       = keycloak_role.kubert_assistant_kubectl_view.name
}

output "kubert_assistant_helm_admin_role" {
  description = "Name of the Lobe Chat kubert-assistant-helm-admin role"
  value       = keycloak_role.kubert_assistant_helm_admin.name
}

output "kubert_assistant_kubectl_admin_role" {
  description = "Name of the Lobe Chat kubert-assistant-kubectl-admin role"
  value       = keycloak_role.kubert_assistant_kubectl_admin.name
}

output "kubert_assistant_admin_role" {
  description = "Name of the Lobe Chat kubert-assistant-admin role"
  value       = keycloak_role.kubert_assistant_admin.name
}

output "kubert_assistant_view_role" {
  description = "Name of the Lobe Chat kubert-assistant-view role"
  value       = keycloak_role.kubert_assistant_view.name
}

output "kubert_assistant_sql_server_view_role" {
  description = "Name of the Lobe Chat kubert assistant SQL Server view role"
  value       = keycloak_role.kubert_assistant_sql_server_view.name
}

output "kubert_assistant_sql_server_admin_role" {
  description = "Name of the Lobe Chat kubert assistant SQL Server admin role"
  value       = keycloak_role.kubert_assistant_sql_server_admin.name
}

output "client_ollama_vault_kv_path" {
  value       = var.client_ol_vault_client_path
  description = "Ollama Vault KV path to credentials"
}

output "client_ollama_client_id" {
  value       = var.client_ol_client_id
  description = "Ollama Client ID"
}

output "client_ollama_role_admin" {
  value       = var.client_ol_role_admin
  description = "Ollama Client Admin role"
}

# LangFlow Keycloak Client Outputs

output "client_langflow_vault_kv_path" {
  value       = var.client_lg_vault_client_path
  description = "LangFlow Vault KV path to credentials"
}

output "client_langflow_client_id" {
  value       = var.client_lg_client_id
  description = "LangFlow Client ID"
}

output "client_langflow_role_admin" {
  value       = var.langflow_superuser_role
  description = "LangFlow Superuser Role"
}

# LangFlow Test User Outputs
output "langflow_test_admin_user_password" {
  value = var.langflow_admin_user_password
  description = "LangFlow test admin user password"
}
output "langflow_test_regular_user_password" {
  value = var.langflow_regular_user_password
  description = "LangFlow test regular user password"
}
output "langflow_test_admin_user_username" {
  value = var.langflow_admin_users_username
  description = "LangFlow admin user username"
}
output "langflow_test_regular_user_username" {
  value = var.langflow_regular_users_username
  description = "LangFlow regular user username"
}
