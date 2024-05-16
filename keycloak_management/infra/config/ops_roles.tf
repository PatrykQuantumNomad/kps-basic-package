/*
    Copyright 2024 Translucent Computing Inc

    Resources for Ops Roles
*/

# pull realm management client to get roles for ops
data "keycloak_openid_client" "realm_management" {
  realm_id  = keycloak_realm.realm_ops.id
  client_id = "realm-management"
}

# pull Ops realm admin role
data "keycloak_role" "realm_ops_admin" {
  realm_id  = keycloak_realm.realm_ops.id
  client_id = data.keycloak_openid_client.realm_management.id
  name      = "realm-admin"
}

# Create Ops default role
resource "keycloak_role" "realm_role_ops" {
  realm_id    = keycloak_realm.realm_ops.id
  name        = var.role_ops_name
  description = var.role_ops_description
}

# create ops group
resource "keycloak_group" "group_admin_ops" {
  realm_id = keycloak_realm.realm_ops.id
  name     = var.group_ops_name
}

# Create Keycloak TC user to link with Google provider users
resource "keycloak_user" "users_ops" {
  for_each = toset(var.ops_users)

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

# add users to ops group
resource "keycloak_group_memberships" "group_admin_members_ops" {
  depends_on = [ keycloak_user.users_admin, keycloak_user.users_ops ]
  realm_id = keycloak_realm.realm_ops.id
  group_id = keycloak_group.group_admin_ops.id
  members  = concat(var.ops_users, var.admin_users)
}

# add ops role to ops group
resource "keycloak_group_roles" "group_admin_roles_ops" {
  realm_id = keycloak_realm.realm_ops.id
  group_id = keycloak_group.group_admin_ops.id

  role_ids = [
    keycloak_role.realm_role_ops.id,
    data.keycloak_role.realm_ops_admin.id,
    keycloak_role.client_role_grafana_admin.id,
    keycloak_role.client_role_grafana_editor.id,
    keycloak_role.client_role_grafana_viewer.id
  ]
}
