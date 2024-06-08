/*
    Copyright 2024 Translucent Computing Inc

    Resources for Ops Lobechat Client
*/

# Create client for Lobechat login
resource "keycloak_openid_client" "openid_client_lc" {
  realm_id                  = keycloak_realm.realm_ops.id
  enabled                   = true
  client_id                 = var.client_lc_client_id
  name                      = var.client_lc_name
  description               = var.client_lc_description
  valid_redirect_uris       = var.client_lc_redirect_urls
  access_type               = "CONFIDENTIAL"
  client_authenticator_type = "client-secret"
  standard_flow_enabled     = true
  full_scope_allowed        = true
  login_theme               = "keycloak"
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
    keycloak_openid_client_scope.client_scope_group.name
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
