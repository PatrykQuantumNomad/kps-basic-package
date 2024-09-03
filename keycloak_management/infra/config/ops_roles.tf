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

# pull Ops realm offline role
data "keycloak_role" "realm_ops_offline" {
  realm_id  = keycloak_realm.realm_ops.id
  name      = "offline_access"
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
    keycloak_role.client_role_grafana_viewer.id,
    keycloak_role.client_role_am_admin.id,
    keycloak_role.client_role_oc_admin.id,
    data.keycloak_role.realm_ops_offline.id,
    # keycloak_role.client_role_hl_admin.id,
    keycloak_role.client_role_ol_admin.id
  ]
}
