/*
    Copyright 2024 Translucent Computing Inc

    Resources for Ops Realm
*/

resource "keycloak_realm" "realm_ops" {
  realm                                   = var.realm_ops
  enabled                                 = true
  display_name                            = var.realm_ops_display_name
  display_name_html                       = var.realm_ops_display_name_html
  login_theme                             = "base"
  user_managed_access                     = false
  registration_allowed                    = false
  registration_email_as_username          = false
  edit_username_allowed                   = false
  reset_password_allowed                  = false
  remember_me                             = false
  verify_email                            = false
  login_with_email_allowed                = true
  duplicate_emails_allowed                = false
  ssl_required                            = "external"
  default_signature_algorithm             = "RS256"
  revoke_refresh_token                    = false
  refresh_token_max_reuse                 = 0
  access_token_lifespan                   = var.realm_ops_access_token_lifespan
  access_token_lifespan_for_implicit_flow = var.realm_ops_access_token_lifespan_for_implicit_flow
  access_code_lifespan                    = "1m"
  access_code_lifespan_login              = "5m"
  access_code_lifespan_user_action        = "30m"
  oauth2_device_code_lifespan             = "10m"
  oauth2_device_polling_interval          = 600
  sso_session_idle_timeout                = var.realm_ops_sso_session_idle_timeout
  sso_session_max_lifespan                = var.realm_ops_sso_session_max_lifespan
  offline_session_idle_timeout            = "240h"
  offline_session_max_lifespan_enabled    = false
  security_defenses {
    headers {
      x_frame_options                     = "DENY"
      content_security_policy             = "frame-src 'self'; frame-ancestors 'self'; object-src 'none';"
      content_security_policy_report_only = ""
      x_content_type_options              = "nosniff"
      x_robots_tag                        = "none"
      x_xss_protection                    = "1; mode=block"
      strict_transport_security           = "max-age=31536000; includeSubDomains"
    }
    brute_force_detection {
      permanent_lockout                = false
      max_login_failures               = 30
      wait_increment_seconds           = 60
      quick_login_check_milli_seconds  = 1000
      minimum_quick_login_wait_seconds = 60
      max_failure_wait_seconds         = 900
      failure_reset_time_seconds       = 43200
    }
  }
}

# configure logs
resource "keycloak_realm_events" "realm_events_ops" {
  realm_id = keycloak_realm.realm_ops.id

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
data "vault_generic_secret" "google_ops" {
  path = "${data.terraform_remote_state.vault_config.outputs.vault_kv_2_path}/${var.google_vault_client_path}"
}

# create custom flow
resource "keycloak_authentication_flow" "flow_kubert_ops" {
  realm_id = keycloak_realm.realm_ops.id
  alias    = "kubert-first-login-ops"
}

# first step in the google login flow is to create user if it does not exist
resource "keycloak_authentication_execution" "create_user_if_unique_ops" {
  realm_id          = keycloak_realm.realm_ops.id
  parent_flow_alias = keycloak_authentication_flow.flow_kubert_ops.alias
  authenticator     = "idp-create-user-if-unique"
  requirement       = "ALTERNATIVE"
}

# OR link google user to keycloak user
resource "keycloak_authentication_execution" "automatically_set_existing_user_ops" {
  depends_on        = [keycloak_authentication_execution.create_user_if_unique_ops]
  realm_id          = keycloak_realm.realm_ops.id
  parent_flow_alias = keycloak_authentication_flow.flow_kubert_ops.alias
  authenticator     = "idp-auto-link"
  requirement       = "ALTERNATIVE"
}

# Configure Google provider
resource "keycloak_oidc_google_identity_provider" "google_ops" {
  realm                         = keycloak_realm.realm_ops.id
  enabled                       = true
  store_token                   = true
  add_read_token_role_on_create = true
  trust_email                   = true
  hosted_domain                 = var.hosted_domain
  use_user_ip_param             = true
  sync_mode                     = "IMPORT"
  first_broker_login_flow_alias = keycloak_authentication_flow.flow_kubert_ops.alias
  client_id                     = data.vault_generic_secret.google_ops.data["client_id"]
  client_secret                 = data.vault_generic_secret.google_ops.data["client_secret"]
}

# Create client scope to add group to token
resource "keycloak_openid_client_scope" "client_scope_group" {
  realm_id               = keycloak_realm.realm_ops.id
  name                   = "groups"
  description            = "When requested, this scope will map a user's group memberships to a claim"
  include_in_token_scope = true
  gui_order              = 1
}

# Create Keycloak TC user to link with Google provider users
resource "keycloak_user" "users_ops" {
  for_each = toset(concat(var.ops_users, var.admin_users))

  realm_id = keycloak_realm.realm_ops.id
  username = each.value
  email    = each.value
  enabled  = true
  email_verified = true

  federated_identity {
    identity_provider = keycloak_oidc_google_identity_provider.google.alias
    user_id           = each.value
    user_name         = each.value
  }
}
