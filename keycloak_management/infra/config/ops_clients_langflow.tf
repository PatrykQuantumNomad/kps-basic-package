/*
    Copyright 2024 Translucent Computing Inc

    Resources for Ops LangFlow Client
*/

# Create client for LangFlow login
resource "keycloak_openid_client" "openid_client_lg" {
  realm_id                     = keycloak_realm.realm_ops.id
  enabled                      = true
  client_id                    = var.client_lg_client_id
  name                         = var.client_lg_name
  description                  = var.client_lg_description
  valid_redirect_uris          = var.client_lg_redirect_urls
  access_type                  = "CONFIDENTIAL"
  client_authenticator_type    = "client-secret"
  standard_flow_enabled        = true
  direct_access_grants_enabled = true
  service_accounts_enabled     = true
  full_scope_allowed           = true
  use_refresh_tokens           = true
  login_theme                  = "kubert-theme"
  access_token_lifespan        = 1800 # set it to 30 min = 60 * 30
}

# Create default scope for client
resource "keycloak_openid_client_default_scopes" "client_default_scopes_lg" {
  realm_id  = keycloak_realm.realm_ops.id
  client_id = keycloak_openid_client.openid_client_lg.id
  default_scopes = [
    "profile",
    "email",
    "roles",
    "web-origins",
    "role_list",
    "offline_access",
    keycloak_openid_client_scope.client_scope_group.name
  ]
}

resource "keycloak_openid_client_optional_scopes" "client_optional_scopes_lg" {
  realm_id  = keycloak_realm.realm_ops.id
  client_id = keycloak_openid_client.openid_client_lg.id

  optional_scopes = [
    "microprofile-jwt",
  ]
}

# Create an audience mapper to ensure LangFlow is included in the Access Token's `aud` claim
resource "keycloak_openid_audience_protocol_mapper" "aud_mapper_lg" {
  realm_id  = keycloak_realm.realm_ops.id
  client_id = keycloak_openid_client.openid_client_lg.id

  name                     = "add-langflow-aud"
  included_client_audience = keycloak_openid_client.openid_client_lg.client_id
  add_to_access_token      = true
  add_to_id_token          = true
}

resource "keycloak_role" "kubert_langflow_superuser" {
  realm_id  = keycloak_realm.realm_ops.id
  client_id = keycloak_openid_client.openid_client_lg.id
  name      = var.langflow_superuser_role
}

# save Lobechat client secret into Vault
resource "vault_generic_secret" "kv_lg" {
  path = "${data.terraform_remote_state.vault_config.outputs.vault_kv_2_path}/${var.client_lg_vault_client_path}"

  data_json = <<EOT
{
  "${var.client_id_key}": "${var.client_lg_client_id}",
  "${var.client_secret_key}": "${keycloak_openid_client.openid_client_lg.client_secret}"
}
EOT
}

# Query Keycloak users by email
data "keycloak_user" "langflow_admin_users" {
  depends_on = [ keycloak_user.users_admin, keycloak_user.users_ops ]
  for_each = { for email in var.langflow_admin_users : email => email }
  realm_id = keycloak_realm.realm_ops.id
  username = each.value
}

# Assign the admin role to each admin user
resource "keycloak_user_roles" "langflow_admin_user_roles" {
  for_each = { for email, user in data.keycloak_user.langflow_admin_users : email => user }
  realm_id = keycloak_realm.realm_ops.id
  user_id  = each.value.id

  role_ids = [
    keycloak_role.kubert_langflow_superuser.id
  ]
}


# Create test users
resource "keycloak_user" "regular_lg" {
  realm_id = keycloak_realm.realm_ops.id
  username = var.langflow_regular_users_username
  enabled  = true

  initial_password {
    value     = var.langflow_regular_user_password
    temporary = false
  }
}

resource "keycloak_user" "admin_lg" {
  realm_id = keycloak_realm.realm_ops.id
  username = var.langflow_admin_users_username
  enabled  = true

  initial_password {
    value     = var.langflow_admin_user_password
    temporary = false
  }
}

resource "keycloak_user_roles" "admin_roles_lg" {
  realm_id = keycloak_realm.realm_ops.id
  user_id  = keycloak_user.admin_lg.id

  role_ids = [
    keycloak_role.kubert_langflow_superuser.id,
    data.keycloak_role.realm_ops_offline.id
  ]
}
