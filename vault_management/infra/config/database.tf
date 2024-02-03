/**
 * Database resources for Vault config.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {
  database_host = format("%s.%s.svc.cluster.local", var.pki_database_sso_service_name,local.namespace_sso)
  database_name = data.terraform_remote_state.postgresql.outputs.database_name
  database_username = data.terraform_remote_state.postgresql.outputs.database_username
  database_temp_password = data.terraform_remote_state.postgresql.outputs.temp_password
  database_sso_secret_mount_path = data.terraform_remote_state.vault.outputs.vault_mount_path_database_sso_secret
  password_policy = data.terraform_remote_state.vault_bootstrap.outputs.password_policy
}


# Enable Database SSO secrets engine
resource "vault_mount" "database_sso" {
  type        = "database"
  path        = var.database_path
  description = "Database secrets engine."
}

# Creates a Database Secret Backend connection in Vault.
resource "vault_database_secret_backend_connection" "postgres_sso" {
  backend       = vault_mount.database_sso.path
  name          = "postgres-sso"
  allowed_roles = [var.database_sso_role_name, var.database_sso_keycloak_static_role]

  postgresql {
    connection_url = "postgres://{{username}}:{{password}}@${local.database_host}:5432/${local.database_name}?sslmode=verify-full&sslrootcert=${local.database_sso_secret_mount_path}/ca.crt&sslcert=${local.database_sso_secret_mount_path}/tls.crt&sslkey=${local.database_sso_secret_mount_path}/tls.key"
    max_open_connections = 100
    max_idle_connections = 10
    max_connection_lifetime = 0
    disable_escaping = true
    username = "postgres"
    password = local.database_temp_password
  }
}

# create a role to manage dynamic credentials
resource "vault_database_secret_backend_role" "postgresql_sso" {
  backend    = vault_mount.database_sso.path
  name       = var.database_sso_role_name
  db_name    = vault_database_secret_backend_connection.postgres_sso.name
  creation_statements = [
    "CREATE ROLE \"{{name}}\" WITH LOGIN ENCRYPTED PASSWORD '{{password}}' VALID UNTIL '{{expiration}}'",
    "GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO \"{{name}}\"",
    "GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO \"{{name}}\"",
    "GRANT ALL PRIVILEGES ON ALL FUNCTIONS IN SCHEMA public TO \"{{name}}\""
  ]
  revocation_statements = [
    "ALTER ROLE \"{{name}}\" NOLOGIN"
  ]
  renew_statements = [
    "ALTER ROLE \"{{name}}\" VALID UNTIL '{{expiration}}'"
  ]
  default_ttl = var.database_sso_role_default_ttl
  max_ttl     = var.database_sso_role_max_ttl
  credential_type = "password"
  credential_config = {
    password_policy = local.password_policy
  }
}

# create a role to manage static credentials for keycloak database user
resource "vault_database_secret_backend_static_role" "postgresql_sso_keycloak" {
  backend             = vault_mount.database_sso.path
  name                = var.database_sso_keycloak_static_role
  db_name             = vault_database_secret_backend_connection.postgres_sso.name
  username            = local.database_username
  rotation_period     = var.database_sso_static_role_rotation_period
  rotation_statements = ["ALTER USER \"{{name}}\" WITH PASSWORD '{{password}}';"]
}
