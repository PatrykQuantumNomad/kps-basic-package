/*
    Copyright 2024 Translucent Computing Inc

    Resources for Ops Grafana Client
*/

# Create client for Grafana login
resource "keycloak_openid_client" "openid_client_grafana" {
  realm_id                  = keycloak_realm.realm_ops.id
  enabled                   = true
  client_id                 = var.client_grafana_client_id
  name                      = var.client_grafana_name
  description               = var.client_grafana_description
  valid_redirect_uris       = [var.client_grafana_redirect_url]
  access_type               = "CONFIDENTIAL"
  client_authenticator_type = "client-secret"
  standard_flow_enabled     = true
  full_scope_allowed        = true
  login_theme               = "kubert-theme"
}

# Create mapper for client roles
resource "keycloak_openid_user_client_role_protocol_mapper" "grafana_role_mapper" {
  realm_id                    = keycloak_realm.realm_ops.id
  client_id                   = keycloak_openid_client.openid_client_grafana.id
  name                        = "Grafana Roles"
  claim_name                  = var.client_grafana_role_claim_name
  multivalued                 = true
  client_id_for_role_mappings = var.client_grafana_client_id
  add_to_id_token             = true
  add_to_access_token         = true
  add_to_userinfo             = true

}

# Create default scope for client
resource "keycloak_openid_client_default_scopes" "client_default_scopes" {
  realm_id  = keycloak_realm.realm_ops.id
  client_id = keycloak_openid_client.openid_client_grafana.id
  default_scopes = [
    "profile",
    "email",
    "roles",
    "web-origins",
    "role_list",
    keycloak_openid_client_scope.client_scope_group.name
  ]
}

# Create grafana Admin client role
resource "keycloak_role" "client_role_grafana_admin" {
  realm_id  = keycloak_realm.realm_ops.id
  client_id = keycloak_openid_client.openid_client_grafana.id
  name      = var.client_grafana_role_admin
}

# Create grafana Editor client role
resource "keycloak_role" "client_role_grafana_editor" {
  realm_id  = keycloak_realm.realm_ops.id
  client_id = keycloak_openid_client.openid_client_grafana.id
  name      = var.client_grafana_role_editor
}

# Create grafana Viewer client role
resource "keycloak_role" "client_role_grafana_viewer" {
  realm_id  = keycloak_realm.realm_ops.id
  client_id = keycloak_openid_client.openid_client_grafana.id
  name      = var.client_grafana_role_viewer
}

# save grafana client secret into Vault
resource "vault_generic_secret" "kv_grafana" {
  path = "${data.terraform_remote_state.vault_config.outputs.vault_kv_2_path}/${var.client_grafana_vault_client_path}"

  data_json = <<EOT
{
  "${var.client_id_key}": "${var.client_grafana_client_id}",
  "${var.client_secret_key}": "${keycloak_openid_client.openid_client_grafana.client_secret}"
}
EOT
}
