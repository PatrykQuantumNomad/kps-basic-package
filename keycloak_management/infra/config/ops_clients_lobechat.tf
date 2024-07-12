/*
    Copyright 2024 Translucent Computing Inc

    Resources for Ops Lobechat Client
*/

# Create client for Lobechat login
resource "keycloak_openid_client" "openid_client_lc" {
  realm_id                     = keycloak_realm.realm_ops.id
  enabled                      = true
  client_id                    = var.client_lc_client_id
  name                         = var.client_lc_name
  description                  = var.client_lc_description
  valid_redirect_uris          = var.client_lc_redirect_urls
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
resource "keycloak_openid_client_default_scopes" "client_default_scopes_lc" {
  realm_id  = keycloak_realm.realm_ops.id
  client_id = keycloak_openid_client.openid_client_lc.id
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

resource "keycloak_openid_client_optional_scopes" "client_optional_scopes_lc" {
  realm_id  = keycloak_realm.realm_ops.id
  client_id = keycloak_openid_client.openid_client_lc.id

  optional_scopes = [
    "microprofile-jwt",
  ]
}

resource "keycloak_role" "kubert_assistant_opencost" {
  realm_id  = keycloak_realm.realm_ops.id
  client_id = keycloak_openid_client.openid_client_lc.id
  name      = var.lobe_chat_roles.kubert_assistant_opencost
}

resource "keycloak_role" "kubert_assistant_popeye" {
  realm_id  = keycloak_realm.realm_ops.id
  client_id = keycloak_openid_client.openid_client_lc.id
  name      = var.lobe_chat_roles.kubert_assistant_popeye
}

resource "keycloak_role" "kubert_assistant_helm_view" {
  realm_id  = keycloak_realm.realm_ops.id
  client_id = keycloak_openid_client.openid_client_lc.id
  name      = var.lobe_chat_roles.kubert_assistant_helm_view
}

resource "keycloak_role" "kubert_assistant_kubectl_view" {
  realm_id  = keycloak_realm.realm_ops.id
  client_id = keycloak_openid_client.openid_client_lc.id
  name      = var.lobe_chat_roles.kubert_assistant_kubectl_view
}

resource "keycloak_role" "kubert_assistant_sql_server_view" {
  realm_id  = keycloak_realm.realm_ops.id
  client_id = keycloak_openid_client.openid_client_lc.id
  name      = var.lobe_chat_roles.kubert-assistant-sql-server-view
}

resource "keycloak_role" "kubert_assistant_helm_admin" {
  realm_id  = keycloak_realm.realm_ops.id
  client_id = keycloak_openid_client.openid_client_lc.id
  name      = var.lobe_chat_roles.kubert_assistant_helm_admin

  composite_roles = [
    keycloak_role.kubert_assistant_helm_view.id
  ]
}

resource "keycloak_role" "kubert_assistant_kubectl_admin" {
  realm_id  = keycloak_realm.realm_ops.id
  client_id = keycloak_openid_client.openid_client_lc.id
  name      = var.lobe_chat_roles.kubert_assistant_kubectl_admin

  composite_roles = [
    keycloak_role.kubert_assistant_kubectl_view.id
  ]
}

resource "keycloak_role" "kubert_assistant_sql_server_admin" {
  realm_id  = keycloak_realm.realm_ops.id
  client_id = keycloak_openid_client.openid_client_lc.id
  name      = var.lobe_chat_roles.kubert-assistant-sql-server-admin

  composite_roles = [
    keycloak_role.kubert_assistant_sql_server_view.id
  ]
}

resource "keycloak_role" "kubert_assistant_view" {
  realm_id  = keycloak_realm.realm_ops.id
  client_id = keycloak_openid_client.openid_client_lc.id
  name      = var.lobe_chat_roles.kubert_assistant_view

  composite_roles = [
    keycloak_role.kubert_assistant_opencost.id,
    keycloak_role.kubert_assistant_popeye.id,
    keycloak_role.kubert_assistant_helm_view.id,
    keycloak_role.kubert_assistant_kubectl_view.id,
    keycloak_role.kubert_assistant_sql_server_view.id
  ]
}

resource "keycloak_role" "kubert_assistant_admin" {
  realm_id  = keycloak_realm.realm_ops.id
  client_id = keycloak_openid_client.openid_client_lc.id
  name      = var.lobe_chat_roles.kubert_assistant_admin

  composite_roles = [
    keycloak_role.kubert_assistant_opencost.id,
    keycloak_role.kubert_assistant_popeye.id,
    keycloak_role.kubert_assistant_helm_admin.id,
    keycloak_role.kubert_assistant_kubectl_admin.id,
    keycloak_role.kubert_assistant_sql_server_admin.id
  ]
}

# save Lobechat client secret into Vault
resource "vault_generic_secret" "kv_lc" {
  path = "${data.terraform_remote_state.vault_config.outputs.vault_kv_2_path}/${var.client_lc_vault_client_path}"

  data_json = <<EOT
{
  "${var.client_id_key}": "${var.client_lc_client_id}",
  "${var.client_secret_key}": "${keycloak_openid_client.openid_client_lc.client_secret}"
}
EOT
}


# Query Keycloak users by email
data "keycloak_user" "lobe_chat_admin_users" {
  depends_on = [ keycloak_user.users_admin, keycloak_user.users_ops ]
  for_each = { for email in var.lobe_chat_admin_users : email => email }
  realm_id = keycloak_realm.realm_ops.id
  username = each.value
}
data "keycloak_user" "lobe_chat_view_users" {
  depends_on = [ keycloak_user.users_admin, keycloak_user.users_ops ]
  for_each = { for email in var.lobe_chat_view_users : email => email }
  realm_id = keycloak_realm.realm_ops.id
  username = each.value
}

# Assign the kubert-assistant-admin role to each admin user
resource "keycloak_user_roles" "lobe_chat_admin_user_roles" {
  for_each = { for email, user in data.keycloak_user.lobe_chat_admin_users : email => user }
  realm_id = keycloak_realm.realm_ops.id
  user_id  = each.value.id

  role_ids = [
    keycloak_role.kubert_assistant_admin.id
  ]
}

# Assign the kubert-assistant-view role to each view user
resource "keycloak_user_roles" "lobe_chat_view_user_roles" {
  for_each = { for email, user in data.keycloak_user.lobe_chat_view_users : email => user }
  realm_id = keycloak_realm.realm_ops.id
  user_id  = each.value.id

  role_ids = [
    keycloak_role.kubert_assistant_view.id
  ]
}

# Create test users
resource "keycloak_user" "view_lc" {
  realm_id = keycloak_realm.realm_ops.id
  username = "assistant-view"
  enabled  = true

  initial_password {
    value     = var.lobe_chat_view_user_password
    temporary = false
  }
}

resource "keycloak_user_roles" "user_view_roles_lc" {
  realm_id = keycloak_realm.realm_ops.id
  user_id  = keycloak_user.view_lc.id

  role_ids = [
    keycloak_role.kubert_assistant_view.id,
    data.keycloak_role.realm_ops_offline.id
  ]
}

resource "keycloak_user" "admin_lc" {
  realm_id = keycloak_realm.realm_ops.id
  username = "assistant-admin"
  enabled  = true

  initial_password {
    value     = var.lobe_chat_admin_user_password
    temporary = false
  }
}

resource "keycloak_user_roles" "user_admin_roles_lc" {
  realm_id = keycloak_realm.realm_ops.id
  user_id  = keycloak_user.admin_lc.id

  role_ids = [
    keycloak_role.kubert_assistant_admin.id,
    data.keycloak_role.realm_ops_offline.id
  ]
}
