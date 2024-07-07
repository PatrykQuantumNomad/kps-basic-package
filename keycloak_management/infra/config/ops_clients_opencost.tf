/*
    Copyright 2024 Translucent Computing Inc

    Resources for Ops OpenCost Client
*/

# Create client for OpenCost login
resource "keycloak_openid_client" "openid_client_oc" {
  realm_id                  = keycloak_realm.realm_ops.id
  enabled                   = true
  client_id                 = var.client_oc_client_id
  name                      = var.client_oc_name
  description               = var.client_oc_description
  valid_redirect_uris       = [var.client_oc_redirect_url]
  access_type               = "CONFIDENTIAL"
  client_authenticator_type = "client-secret"
  standard_flow_enabled     = true
  full_scope_allowed        = true
  login_theme               = "kubert-theme"
}

# Create a groups mapper - will be used by Oauth proxy
resource "keycloak_openid_group_membership_protocol_mapper" "group_membership_mapper_oc" {
  realm_id            = keycloak_realm.realm_ops.id
  client_id           = keycloak_openid_client.openid_client_oc.id
  name                = "Groups"
  claim_name          = "groups"
  full_path           = true
  add_to_id_token     = true
  add_to_access_token = true
  add_to_userinfo     = true
}

# Create an audiance mapper - will be used by Oauth proxy
resource "keycloak_openid_audience_protocol_mapper" "audience_mapper_oc" {
  realm_id                 = keycloak_realm.realm_ops.id
  client_id                = keycloak_openid_client.openid_client_oc.id
  name                     = "Audiance"
  included_client_audience = "opencost"
  add_to_id_token          = true
  add_to_access_token      = true
}

# Create default scope for client
resource "keycloak_openid_client_default_scopes" "client_default_scopes_oc" {
  realm_id  = keycloak_realm.realm_ops.id
  client_id = keycloak_openid_client.openid_client_oc.id
  default_scopes = [
    "profile",
    "email",
    "roles",
    "web-origins",
    "role_list",
    keycloak_openid_client_scope.client_scope_group.name
  ]
}

# Create OpenCost Admin client role
resource "keycloak_role" "client_role_oc_admin" {
  realm_id  = keycloak_realm.realm_ops.id
  client_id = keycloak_openid_client.openid_client_oc.id
  name      = var.client_oc_role_admin
}

# save OpenCost client secret into Vault
resource "vault_generic_secret" "kv_oc" {
  path = "${data.terraform_remote_state.vault_config.outputs.vault_kv_2_path}/${var.client_oc_vault_client_path}"
  data_json = <<EOT
{
  "${var.client_id_key}": "${var.client_oc_client_id}",
  "${var.client_secret_key}": "${keycloak_openid_client.openid_client_oc.client_secret}"
}
EOT
}
