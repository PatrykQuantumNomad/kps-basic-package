/**
 * Database resources for Vault configuration.
 *
 * This Terraform configuration manages the integration of a PostgreSQL database
 * with HashiCorp Vault to enable dynamic and static secret management for SSO.
 *
 * Resources include mounting the database secrets engine, configuring the
 * backend connection, and creating roles for dynamic and static credentials.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {
  # Construct the database host URL
  database_host = format("%s.%s.svc.cluster.local", var.pki_database_sso_service_name,local.namespace_sso)

  # Fetch the database name, username, and temporary password from remote state
  database_name =  try(data.terraform_remote_state.postgresql[0].outputs.database_name, null)
  database_username = try(data.terraform_remote_state.postgresql[0].outputs.database_username, null)
  database_temp_password = try(data.terraform_remote_state.postgresql[0].outputs.temp_password, null)
  database_metrics_username = try(data.terraform_remote_state.postgresql[0].outputs.database_username_metrics, null)

  # Fetch the Vault mount path for the SSO secret
  database_sso_secret_mount_path = try(data.terraform_remote_state.vault.outputs.vault_mount_path_database_sso_secret,null)
}


# Enable Database SSO secrets engine in Vault
resource "vault_mount" "database" {
  count   = var.configure_sso_database ? 1 : 0
  type        = "database"
  path        = var.database_path
  description = "Database secrets engine."
}

# Create a Database Secret Backend connection in Vault for PostgreSQL SSO
resource "vault_database_secret_backend_connection" "postgres_sso" {
  count   = var.configure_sso_database ? 1 : 0
  backend       = vault_mount.database[0].path
  name          = "postgres-sso"
  allowed_roles = [var.database_sso_role_name, var.database_sso_keycloak_static_role, var.database_sso_metrics_static_role]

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

# Create a role to manage dynamic credentials in Vault for PostgreSQL SSO
resource "vault_database_secret_backend_role" "postgresql_sso" {
  count   = var.configure_sso_database ? 1 : 0
  backend    = vault_mount.database[0].path
  name       = var.database_sso_role_name
  db_name    = vault_database_secret_backend_connection.postgres_sso[0].name
  creation_statements = [
    "CREATE ROLE \"{{name}}\" WITH LOGIN ENCRYPTED PASSWORD '{{password}}' VALID UNTIL '{{expiration}}'",
    "GRANT ALL ON SCHEMA public TO \"{{name}}\" WITH GRANT OPTION",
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

# Create a static role for Keycloak database user in Vault for PostgreSQL SSO
resource "vault_database_secret_backend_static_role" "postgresql_sso_keycloak" {
  count   = var.configure_sso_database ? 1 : 0
  backend             = vault_mount.database[0].path
  name                = var.database_sso_keycloak_static_role
  db_name             = vault_database_secret_backend_connection.postgres_sso[0].name
  username            = local.database_username
  rotation_period     = var.database_sso_static_role_rotation_period
  rotation_statements = ["ALTER USER \"{{name}}\" WITH PASSWORD '{{password}}';"]
}

# Create a static role for Metrics database user in Vault for PostgreSQL SSO
resource "vault_database_secret_backend_static_role" "postgresql_sso_metrics" {
  count   = var.configure_sso_database ? 1 : 0
  backend             = vault_mount.database[0].path
  name                = var.database_sso_metrics_static_role
  db_name             = vault_database_secret_backend_connection.postgres_sso[0].name
  username            = local.database_metrics_username
  rotation_period     = var.database_sso_static_role_rotation_period
  rotation_statements = ["ALTER USER \"{{name}}\" WITH PASSWORD '{{password}}';"]
}
