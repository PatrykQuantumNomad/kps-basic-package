/**
*  Main resources for managing Keycloak
*
*  Copyright 2024 Translucent Computing Inc
*/

# Configure Vault provider
# The credentials are expected to be set as ENV vars.
provider "vault" {
  address      = data.terraform_remote_state.vault.outputs.vault_internal_ingress_url
  auth_login_userpass {
    mount="userpass"
  }
}

# Configure Keycloak provider
# The credentials are expected to be set as ENV vars.
# KEYCLOAK_CLIENT_ID and KEYCLOAK_CLIENT_SECRET are provided by Atlantis
provider "keycloak" {
  url = "https://${data.terraform_remote_state.keycloak.outputs.keycloak_domain}"
}

# retrieve master realm
data "keycloak_realm" "realm_master" {
  realm = "master"
}

# configure logs
resource "keycloak_realm_events" "realm_events" {
  realm_id = data.keycloak_realm.realm_master.id

  events_enabled    = true
  events_expiration = 0

  admin_events_enabled         = true
  admin_events_details_enabled = true

  enabled_event_types = [
    "LOGIN",
    "LOGIN_ERROR",
    "REGISTER",
    "REGISTER_ERROR",
    "LOGOUT",
    "LOGOUT_ERROR",
    "CODE_TO_TOKEN",
    "CODE_TO_TOKEN_ERROR",
    "CLIENT_LOGIN",
    "CLIENT_LOGIN_ERROR",
    "FEDERATED_IDENTITY_LINK",
    "FEDERATED_IDENTITY_LINK_ERROR",
    "REMOVE_FEDERATED_IDENTITY",
    "REMOVE_FEDERATED_IDENTITY_ERROR",
    "UPDATE_EMAIL",
    "UPDATE_EMAIL_ERROR",
    "UPDATE_PROFILE",
    "UPDATE_PROFILE_ERROR",
    "UPDATE_PASSWORD",
    "UPDATE_PASSWORD_ERROR",
    "UPDATE_TOTP",
    "UPDATE_TOTP_ERROR",
    "VERIFY_EMAIL",
    "VERIFY_EMAIL_ERROR",
    "REMOVE_TOTP",
    "REMOVE_TOTP_ERROR",
    "GRANT_CONSENT",
    "GRANT_CONSENT_ERROR",
    "UPDATE_CONSENT",
    "UPDATE_CONSENT_ERROR",
    "REVOKE_GRANT",
    "REVOKE_GRANT_ERROR",
    "SEND_VERIFY_EMAIL",
    "SEND_VERIFY_EMAIL_ERROR",
    "SEND_RESET_PASSWORD",
    "SEND_RESET_PASSWORD_ERROR",
    "SEND_IDENTITY_PROVIDER_LINK",
    "SEND_IDENTITY_PROVIDER_LINK_ERROR",
    "RESET_PASSWORD",
    "RESET_PASSWORD_ERROR",
    "RESTART_AUTHENTICATION",
    "RESTART_AUTHENTICATION_ERROR",
    "IDENTITY_PROVIDER_LINK_ACCOUNT",
    "IDENTITY_PROVIDER_LINK_ACCOUNT_ERROR",
    "IDENTITY_PROVIDER_FIRST_LOGIN",
    "IDENTITY_PROVIDER_FIRST_LOGIN_ERROR",
    "IDENTITY_PROVIDER_POST_LOGIN",
    "IDENTITY_PROVIDER_POST_LOGIN_ERROR",
    "IMPERSONATE",
    "IMPERSONATE_ERROR",
    "CUSTOM_REQUIRED_ACTION",
    "CUSTOM_REQUIRED_ACTION_ERROR",
    "EXECUTE_ACTIONS",
    "EXECUTE_ACTIONS_ERROR",
    "EXECUTE_ACTION_TOKEN",
    "EXECUTE_ACTION_TOKEN_ERROR",
    "CLIENT_REGISTER",
    "CLIENT_REGISTER_ERROR",
    "CLIENT_UPDATE",
    "CLIENT_UPDATE_ERROR",
    "CLIENT_DELETE",
    "CLIENT_DELETE_ERROR",
    "CLIENT_INITIATED_ACCOUNT_LINKING",
    "CLIENT_INITIATED_ACCOUNT_LINKING_ERROR",
    "TOKEN_EXCHANGE",
    "TOKEN_EXCHANGE_ERROR",
    "PERMISSION_TOKEN"
  ]

  events_listeners = [
    "jboss-logging",
    "metrics-listener"
  ]
}

# Retrieve google credentials
data "vault_generic_secret" "google" {
  path = "${data.terraform_remote_state.vault_config.outputs.vault_kv_2_path}/${data.terraform_remote_state.vault_config.outputs.kv_path_google_oauth}"
}

# create custom flow
resource "keycloak_authentication_flow" "flow_kubert" {
  realm_id = data.keycloak_realm.realm_master.id
  alias    = "kubert-first-login"
}

# first step in the google login flow is to create user if it does not exist
resource "keycloak_authentication_execution" "create_user_if_unique" {
  realm_id          = data.keycloak_realm.realm_master.id
  parent_flow_alias = keycloak_authentication_flow.flow_kubert.alias
  authenticator     = "idp-create-user-if-unique"
  requirement       = "ALTERNATIVE"
}

# OR link google user to keycloak user
resource "keycloak_authentication_execution" "automatically_set_existing_user" {
  depends_on        = [keycloak_authentication_execution.create_user_if_unique]
  realm_id          = data.keycloak_realm.realm_master.id
  parent_flow_alias = keycloak_authentication_flow.flow_kubert.alias
  authenticator     = "idp-auto-link"
  requirement       = "ALTERNATIVE"
}

# Configure Google provider
resource "keycloak_oidc_google_identity_provider" "google" {
  realm                         = data.keycloak_realm.realm_master.id
  enabled                       = true
  store_token                   = true
  add_read_token_role_on_create = true
  trust_email                   = true
  hosted_domain                 = var.hosted_domain
  use_user_ip_param             = true
  sync_mode                     = "IMPORT"
  first_broker_login_flow_alias = keycloak_authentication_flow.flow_kubert.alias
  client_id                     = data.vault_generic_secret.google.data["client_id"]
  client_secret                 = data.vault_generic_secret.google.data["client_secret"]
}

# create admin group
resource "keycloak_group" "group_admin" {
  realm_id = data.keycloak_realm.realm_master.id
  name     = "admin"
}

# retrieve admin role
data "keycloak_role" "role_admin" {
  realm_id = data.keycloak_realm.realm_master.id
  name     = "admin"
}

# add admin role to admin group
resource "keycloak_group_roles" "group_admin_roles" {
  realm_id = data.keycloak_realm.realm_master.id
  group_id = keycloak_group.group_admin.id

  role_ids = [
    data.keycloak_role.role_admin.id,
    keycloak_role.realm_role_ops.id,
    keycloak_role.client_role_grafana_admin.id,
    keycloak_role.client_role_grafana_editor.id,
    keycloak_role.client_role_grafana_viewer.id,
    keycloak_role.client_role_am_admin.id,
    keycloak_role.client_role_oc_admin.id,
    # keycloak_role.client_role_hl_admin.id,
    keycloak_role.client_role_ol_admin.id
  ]
}

# Create Keycloak TC user
resource "keycloak_user" "users_admin" {
  for_each = toset(var.admin_users)

  realm_id = data.keycloak_realm.realm_master.id
  username = each.value
  email    = each.value
  enabled  = true
  email_verified = true
}

# add users to admin group
resource "keycloak_group_memberships" "group_admin_members" {
  depends_on = [ keycloak_user.users_admin ]
  realm_id = data.keycloak_realm.realm_master.id
  group_id = keycloak_group.group_admin.id
  members  = var.admin_users
}
