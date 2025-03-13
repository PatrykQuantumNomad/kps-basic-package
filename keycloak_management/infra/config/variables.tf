/*
    Copyright 2022 Translucent Computing Inc

    Variable definitions for managing Keycloak.
*/

variable "impersonate_account" {
  type        = string
  description = "The service account that TF used for Google provider."
}

variable "environment" {
  description = "The deployment environment."
  type        = string
}

variable "project_id" {
  description = "Project ID."
  type        = string
}

variable "region" {
  description = "Project default region."
  type        = string
}

variable "cluster_name" {
  description = "Cluster name."
  type        = string
}

variable "cluster_location" {
  description = "Cluster zone or region."
  type        = string
}

# TF data sources

variable "data_gke_man_bucket" {
  description = "TF state GCS bucket for GKE management."
  type        = string
}

variable "data_gke_man_bucket_prefix" {
  description = "Folder for the GCS bucket for GKE management."
  type        = string
}

variable "data_vault_bucket" {
  description = "TF state GCS bucket for Vault deployment."
  type        = string
}

variable "data_vault_bucket_prefix" {
  description = "Folder for the GCS bucket for Vault deployment."
  type        = string
}

variable "data_vault_config_bucket" {
  description = "TF state GCS bucket for Vault configuration."
  type        = string
}

variable "data_vault_config_bucket_prefix" {
  description = "Folder for the GCS bucket for Vault configuration."
  type        = string
}

variable "data_keycloak_bucket" {
  description = "TF state GCS bucket for Keycloak deployment."
  type        = string
}

variable "data_keycloak_bucket_prefix" {
  description = "Folder for the GCS bucket for Keycloak deployment."
  type        = string
}


variable "hosted_domain" {
  type        = string
  description = "Domain that Google will only list accounts for."
}

variable "admin_users" {
  type        = list(string)
  description = "List of admin usernames"
}

variable "realm_ops" {
  type        = string
  description = "Name of Ops realm"
}

variable "realm_ops_display_name" {
  type        = string
  description = "Realm Ops name of the realm that is shown when logging into admin console."
}

variable "realm_ops_display_name_html" {
  type        = string
  description = "Realm Ops name of the realm that is rendered as HTML when logging into admin console."
}

variable "realm_ops_access_token_lifespan" {
  type        = string
  description = "The amount of time an access token can be used before it expires."
}

variable "realm_ops_access_token_lifespan_for_implicit_flow" {
  type        = string
  description = "The amount of time an access token issued with the OpenID Connect Implicit Flow can be used before it expires."
}

variable "realm_ops_sso_session_idle_timeout" {
  type        = string
  description = "The amount of time a session can be idle before it expires."
}

variable "realm_ops_sso_session_max_lifespan" {
  type        = string
  description = "The maximum amount of time before a session expires regardless of activity."
}

variable "ops_users" {
  type        = list(string)
  description = "List of Ops usernames"
}

variable "role_ops_name" {
  type        = string
  description = "Name of Ops role"
}

variable "role_ops_description" {
  type        = string
  description = "Description of Ops role"
}

variable "group_ops_name" {
  type        = string
  description = "Name of Ops group"
}

####################
# Clients Variables
####################

variable "client_grafana_client_id" {
  type        = string
  description = "The Client ID for this client, referenced in the URI during authentication and in issued tokens."
}

variable "client_grafana_name" {
  type        = string
  description = "The display name of this client in the GUI."
}

variable "client_grafana_description" {
  type        = string
  description = "The description of this client in the GUI."
}

variable "client_grafana_redirect_url" {
  type        = string
  description = "Redirect URL to Grafana after login."
}

variable "client_grafana_role_claim_name" {
  type        = string
  description = "The name of the claim to insert into a token."
}

variable "client_grafana_role_admin" {
  type        = string
  description = "Admin Grafana role"
}

variable "client_grafana_role_editor" {
  type        = string
  description = "Editor Grafana role"
}

variable "client_grafana_role_viewer" {
  type        = string
  description = "Viewer Grafana role"
}

variable "client_grafana_vault_client_path" {
  type        = string
  description = "KV secret path to Grafana client in Vault."
}

variable "client_id_key" {
  description = "Client Id key use to store the Client Id"
  type        = string
}

variable "client_secret_key" {
  description = "Client Secret key use to store the Client Secret"
  type        = string
}

variable "client_am_client_id" {
  type        = string
  description = "The Client ID for this client, referenced in the URI during authentication and in issued tokens."
}

variable "client_am_name" {
  type        = string
  description = "The display name of this client in the GUI."
}

variable "client_am_description" {
  type        = string
  description = "The description of this client in the GUI."
}

variable "client_am_redirect_url" {
  type        = string
  description = "Redirect URL"
}

variable "client_am_role_admin" {
  type        = string
  description = "Admin Alertmanager role"
}

variable "client_am_vault_client_path" {
  type        = string
  description = "KV secret path to Alertmanager client in Vault."
}

variable "client_hl_client_id" {
  type        = string
  description = "The Client ID for Headlamp, referenced in the URI during authentication and in issued tokens."
}

variable "client_hl_name" {
  type        = string
  description = "The display name of Headlamp client in the GUI."
}

variable "client_hl_description" {
  type        = string
  description = "The description of Headlamp client in the GUI."
}

variable "client_hl_redirect_url" {
  type        = string
  description = "Headlamp Redirect URL"
}

variable "client_hl_role_admin" {
  type        = string
  description = "Admin Headlamp role"
}

variable "client_hl_vault_client_path" {
  type        = string
  description = "KV secret path to Headlamp client in Vault."
}

variable "client_lc_client_id" {
  type        = string
  description = "The Client ID for Lobechat, referenced in the URI during authentication and in issued tokens."
}

variable "client_lc_name" {
  type        = string
  description = "The display name of Lobechat client in the GUI."
}

variable "client_lc_description" {
  type        = string
  description = "The description of Lobechat client in the GUI."
}

variable "client_lc_redirect_urls" {
  type        = list(string)
  description = "Lobechat Redirect URLs"
}

variable "client_lc_vault_client_path" {
  type        = string
  description = "KV secret path to Lobechat client in Vault."
}

variable "client_oc_client_id" {
  type        = string
  description = "The Client ID for OpenCost client, referenced in the URI during authentication and in issued tokens."
}

variable "client_oc_name" {
  type        = string
  description = "The display name of OpenCost client in the GUI."
}

variable "client_oc_description" {
  type        = string
  description = "The description of OpenCost client in the GUI."
}

variable "client_oc_redirect_url" {
  type        = string
  description = "Redirect URL for OpenCost"
}

variable "client_oc_role_admin" {
  type        = string
  description = "Admin OpenCost role"
}

variable "client_oc_vault_client_path" {
  type        = string
  description = "KV secret path to OpenCost client in Vault."
}

variable "lobe_chat_roles" {
  description = "Keycloak role names for Lobe chat"
  type = object({
    kubert_assistant_opencost      = string
    kubert_assistant_popeye        = string
    kubert_assistant_helm_view     = string
    kubert_assistant_kubectl_view  = string
    kubert_assistant_helm_admin    = string
    kubert_assistant_kubectl_admin = string
    kubert_assistant_admin         = string
    kubert_assistant_view          = string
    kubert_assistant_sql_server_view = string
    kubert_assistant_sql_server_admin  = string
  })
}

variable "lobe_chat_admin_users" {
  description = "List of admin user emails who will have the kubert-assistant-admin role"
  type = list(string)
}

variable "lobe_chat_view_users" {
  description = "List of view only user emails who will have the kubert-assistant-admin role"
  type = list(string)
}

variable "lobe_chat_view_user_password" {
  description = "Password for Lobe chat assistant view user."
  type = string
}

variable "lobe_chat_admin_user_password" {
  description = "Password for Lobe chat assistant admin user."
  type = string
}

variable "client_ol_client_id" {
  type        = string
  description = "The Client ID for Ollama client, referenced in the URI during authentication and in issued tokens."
}

variable "client_ol_name" {
  type        = string
  description = "The display name of Ollama client in the GUI."
}

variable "client_ol_description" {
  type        = string
  description = "The description of Ollama client in the GUI."
}

variable "client_ol_redirect_url" {
  type        = string
  description = "Redirect URL for Ollama"
}

variable "client_ol_role_admin" {
  type        = string
  description = "Admin Ollama role"
}

variable "client_ol_vault_client_path" {
  type        = string
  description = "KV secret path to Ollama client in Vault."
}

# LangFlow variables
variable "client_lg_client_id" {
  type        = string
  description = "The Client ID for LangFlow, referenced in the URI during authentication and in issued tokens."
}

variable "client_lg_name" {
  type        = string
  description = "The display name of LangFlow client in the GUI."
}

variable "client_lg_description" {
  type        = string
  description = "The description of LangFlow client in the GUI."
}

variable "client_lg_redirect_urls" {
  type        = list(string)
  description = "LangFlow Redirect URLs"
}

variable "client_lg_vault_client_path" {
  type        = string
  description = "KV secret path to LangFlow client in Vault."
}

variable "langflow_superuser_role" {
  type        = string
  description = "LangFlow superuser role name"
}

variable "langflow_admin_users" {
  type        = list(string)
  description = "List of admin user emails who will have the LangFlow admin role"
}

variable "langflow_regular_user_password" {
  description = "LangFlow regular user password"
  type        = string
}

variable "langflow_admin_user_password" {
  description = "LangFlow admin user password"
  type        = string
}

variable "langflow_regular_users_username" {
  description = "LangFlow regular user username"
  type        = string
}

variable "langflow_admin_users_username" {
  description = "LangFlow admin user username"
  type        = string
}
