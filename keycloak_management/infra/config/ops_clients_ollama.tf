/*
    Copyright 2024 Translucent Computing Inc

    Resources for Ops Ollama Client
*/

# Create client for Ollama login
resource "keycloak_openid_client" "openid_client_ol" {
  realm_id                  = keycloak_realm.realm_ops.id
  enabled                   = true
  client_id                 = var.client_ol_client_id
  name                      = var.client_ol_name
  description               = var.client_ol_description
  valid_redirect_uris       = [var.client_ol_redirect_url]
  access_type               = "CONFIDENTIAL"
  client_authenticator_type = "client-secret"
  standard_flow_enabled     = true
  full_scope_allowed        = true
  login_theme               = "kubert-theme"
}

# Create a groups mapper - will be used by Oauth proxy
resource "keycloak_openid_group_membership_protocol_mapper" "group_membership_mapper_ol" {
  realm_id            = keycloak_realm.realm_ops.id
  client_id           = keycloak_openid_client.openid_client_ol.id
  name                = "Groups"
  claim_name          = "groups"
  full_path           = true
  add_to_id_token     = true
  add_to_access_token = true
  add_to_userinfo     = true
}

# Create an audience mapper - will be used by Oauth proxy
resource "keycloak_openid_audience_protocol_mapper" "audience_mapper_ol" {
  realm_id                 = keycloak_realm.realm_ops.id
  client_id                = keycloak_openid_client.openid_client_ol.id
  name                     = "Audience"
  included_client_audience = "ollama"
  add_to_id_token          = true
  add_to_access_token      = true
}

# Create default scope for client
resource "keycloak_openid_client_default_scopes" "client_default_scopes_ol" {
  realm_id  = keycloak_realm.realm_ops.id
  client_id = keycloak_openid_client.openid_client_ol.id
  default_scopes = [
    "profile",
    "email",
    "roles",
    "web-origins",
    "role_list",
    keycloak_openid_client_scope.client_scope_group.name
  ]
}

# Create Ollama Admin client role
resource "keycloak_role" "client_role_ol_admin" {
  realm_id  = keycloak_realm.realm_ops.id
  client_id = keycloak_openid_client.openid_client_ol.id
  name      = var.client_ol_role_admin
}

# save OpenCost client secret into Vault
resource "vault_generic_secret" "kv_ol" {
  path = "${data.terraform_remote_state.vault_config.outputs.vault_kv_2_path}/${var.client_ol_vault_client_path}"
  data_json = <<EOT
{
  "${var.client_id_key}": "${var.client_ol_client_id}",
  "${var.client_secret_key}": "${keycloak_openid_client.openid_client_ol.client_secret}"
}
EOT
}
