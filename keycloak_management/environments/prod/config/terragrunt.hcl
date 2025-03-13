# TERRAGRUNT CONFIGURATION
#
# Configuration for the prod environment.
#
# Copyright 2023 Translucent Computing Inc.


# Include configurations that are common used across multiple environments.
include "root" {
  path = find_in_parent_folders()
}

# Include the infra
terraform {
  source = "${get_terragrunt_dir()}/../../../infra/config"
}

locals {
  # Automatically load environment-level variables
  environment_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))

  # Unpack variables for easy access
  project_id       = local.environment_vars.locals.project_id
  region           = local.environment_vars.locals.region
  short_region     = local.environment_vars.locals.short_region
  zone1            = local.environment_vars.locals.zone1
  service_account  = local.environment_vars.locals.service_account

  # This will get the directory name
  environment = element(split("/",path_relative_to_include()), 0)
}

# Inputs for infra
inputs = {
  environment         = local.environment
  project_id          = local.project_id
  region              = local.region
  short_region        = local.short_region
  impersonate_account = local.service_account
  cluster_name        = "tc-tekstack-kps-${local.environment}-cluster"
  cluster_location    = local.zone1

  # TF state for GKE management
  data_gke_man_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_gke_man_bucket_prefix = "gke/management/${local.environment}/initial"

  # Vault TF state config
  data_vault_bucket          = "tc-tekstack-kps-terraform-state-bucket"
  data_vault_bucket_prefix = "gke/security/vault/${local.environment}"

  # Vault config TF state config
  data_vault_config_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_vault_config_bucket_prefix = "gke/security/vault/${local.environment}/config"

  # Keycloak TF state config
  data_keycloak_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_keycloak_bucket_prefix = "gke/security/keycloak/${local.environment}"

  # Admin users
  admin_users = [
    "patryk@translucentcomputing.com",
    "robert@translucentcomputing.com"
  ]

  # Ops users
  ops_users = [
    "mlagowski@translucentcomputing.com"
  ]

  # Lobe chat Admin users - taken from admin_users or ops_users
  lobe_chat_admin_users = [
    "patryk@translucentcomputing.com",
    "robert@translucentcomputing.com"
  ]

  # Lobe chat View only users - taken from admin_users or ops_users
  lobe_chat_view_users = [
    "mlagowski@translucentcomputing.com"
  ]

  # Google provider
  hosted_domain            = "translucentcomputing.com"

  # Ops realm
  realm_ops                                         = "ops"
  realm_ops_display_name                            = "Ops"
  realm_ops_display_name_html                       = "<div class=\"kc-logo-text\"><span>Ops</span></div>"
  realm_ops_access_token_lifespan                   = "1m"
  realm_ops_access_token_lifespan_for_implicit_flow = "15m"
  realm_ops_sso_session_idle_timeout                = "30m"
  realm_ops_sso_session_max_lifespan                = "10h"

  # Ops role
  role_ops_name        = "ops"
  role_ops_description = "Realm role assgined to Ops users."

  # Ops group
  group_ops_name = "ops"

  client_id_key     = "client_id"
  client_secret_key = "client_secret"

  # Grafana Client
  client_grafana_client_id         = "grafana"
  client_grafana_name              = "Grafana Login"
  client_grafana_description       = "Login config for Grafana dashboard for Kubert cluster."
  client_grafana_redirect_url      = "https://grafana.kubert.tekstackapps.com/login/generic_oauth"
  client_grafana_role_claim_name   = "roles"
  client_grafana_role_admin        = "Admin"
  client_grafana_role_editor       = "Editor"
  client_grafana_role_viewer       = "Viewer"
  client_grafana_vault_client_path = "client/keycloak/grafana"

  # Alertmanager Client
  client_am_client_id         = "alertmanager"
  client_am_name              = "Alertmanager Login"
  client_am_description       = "Login config for Alertmanager for for Kubert cluster."
  client_am_redirect_url      = "https://alerts.kubert.tekstackapps.com/oauth2/callback"
  client_am_role_admin        = "Admin"
  client_am_vault_client_path = "client/keycloak/alertmanager"

  # Headlamp Client
  client_hl_client_id         = "headlamp"
  client_hl_name              = "Headlamp Login"
  client_hl_description       = "Login config for Headlamp for for Kubert cluster."
  client_hl_redirect_url      = "https://headlamp.kubert.tekstackapps.com/oidc-callback"
  client_hl_role_admin        = "Admin"
  client_hl_vault_client_path = "client/keycloak/headlamp"

  # Lobechat Client
  client_lc_client_id         = "lobechat"
  client_lc_name              = "Lobechat Login"
  client_lc_description       = "Login config for Lobechat for for Kubert cluster."
  client_lc_redirect_urls     = ["https://ai.kubert.tekstackapps.com/api/auth/callback/keycloak", "http://localhost:3010/api/auth/callback/keycloak"]
  client_lc_vault_client_path = "client/keycloak/lobechat"

  lobe_chat_roles = {
    kubert_assistant_opencost      = "kubert-assistant-opencost"
    kubert_assistant_popeye        = "kubert-assistant-popeye"
    kubert_assistant_helm_view     = "kubert-assistant-helm-view"
    kubert_assistant_kubectl_view  = "kubert-assistant-kubectl-view"
    kubert_assistant_helm_admin    = "kubert-assistant-helm-admin"
    kubert_assistant_kubectl_admin = "kubert-assistant-kubectl-admin"
    kubert_assistant_admin         = "kubert-assistant-admin"
    kubert_assistant_view          = "kubert-assistant-view"
    kubert_assistant_sql_server_view = "kubert-assistant-sql-server-view"
    kubert_assistant_sql_server_admin = "kubert-assistant-sql-server-admin"
  }

  lobe_chat_view_user_password = "MYOqM6y0uv3c"
  lobe_chat_admin_user_password = "RCiw6S6P5777"

  # OpenCost Client
  client_oc_client_id         = "opencost"
  client_oc_name              = "OpenCost Login"
  client_oc_description       = "Login config for OpenCost for for Kubert cluster."
  client_oc_redirect_url      = "https://cost.kubert.tekstackapps.com/oauth2/callback"
  client_oc_role_admin        = "Admin"
  client_oc_vault_client_path = "client/keycloak/opencost"

  # Ollama Client
  client_ol_client_id         = "ollama"
  client_ol_name              = "Ollama Login"
  client_ol_description       = "Login config for Ollama for for Kubert cluster."
  client_ol_redirect_url      = "https://ollama.kubert.tekstackapps.com/oauth2/callback"
  client_ol_role_admin        = "Admin"
  client_ol_vault_client_path = "client/keycloak/ollama"

  # LangFlow Client
  client_lg_client_id         = "langflow"
  client_lg_name              = "LangFLow Login"
  client_lg_description       = "Login config for LangFlow for for Kubert cluster."
  client_lg_redirect_urls     = ["https://agentic.kubert.tekstackapps.com/keycloak/callback", "http://localhost:3000/keycloak/callback"]
  client_lg_vault_client_path = "client/keycloak/langflow"
  langflow_superuser_role     = "kubert-langflow-admin"

  # LangFlow Admin users
  langflow_admin_users = [
    "patryk@translucentcomputing.com",
  ]

  langflow_regular_user_password = "MYOqM6y0uv3c"
  langflow_admin_user_password   = "RCiw6S6P5777"

  langflow_regular_users_username = "bob"
  langflow_admin_users_username   = "bob-admin"
}
