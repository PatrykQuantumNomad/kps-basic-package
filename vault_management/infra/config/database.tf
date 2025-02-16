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
  # SSO Database config
  database_sso_host = format("%s.%s.svc.cluster.local", var.pki_database_sso_service_name,local.namespace_sso)
  database_sso_name = try(data.terraform_remote_state.postgresql[0].outputs.database_name, null)
  database_sso_port = try(data.terraform_remote_state.postgresql[0].outputs.database_port, null)
  database_sso_username = try(data.terraform_remote_state.postgresql[0].outputs.database_username, null)
  database_sso_temp_password = try(data.terraform_remote_state.postgresql[0].outputs.temp_password, null)
  database_sso_metrics_username = try(data.terraform_remote_state.postgresql[0].outputs.database_username_metrics, null)
  database_sso_secret_mount_path = try(data.terraform_remote_state.vault.outputs.vault_mount_path_database_sso_secret,null)

  # Langflow Database config
  database_langflow_host = format("%s.%s.svc.cluster.local", var.pki_database_langflow_service_name,local.namespace_langflow)
  database_langflow_name = try(data.terraform_remote_state.postgresql_langflow[0].outputs.database_name, null)
  database_langflow_port = try(data.terraform_remote_state.postgresql_langflow[0].outputs.database_port, null)
  database_langflow_username = try(data.terraform_remote_state.postgresql_langflow[0].outputs.database_username, null)
  database_langflow_temp_password = try(data.terraform_remote_state.postgresql_langflow[0].outputs.temp_password, null)
  database_langflow_metrics_username = try(data.terraform_remote_state.postgresql_langflow[0].outputs.database_username_metrics, null)
  database_langflow_secret_mount_path = try(data.terraform_remote_state.vault.outputs.vault_mount_path_database_langflow_secret,null)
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
    connection_url = "postgres://{{username}}:{{password}}@${local.database_sso_host}:${local.database_sso_port}/${local.database_sso_name}?sslmode=verify-full&sslrootcert=${local.database_sso_secret_mount_path}/ca.crt&sslcert=${local.database_sso_secret_mount_path}/tls.crt&sslkey=${local.database_sso_secret_mount_path}/tls.key"
    max_open_connections = 100
    max_idle_connections = 10
    max_connection_lifetime = 0
    disable_escaping = true
    username = "postgres"
    password = local.database_sso_temp_password
  }
}

# Create a Database Secret Backend connection in Vault for PostgreSQL Langflow
resource "vault_database_secret_backend_connection" "postgres_langflow" {
  count   = var.configure_langflow_database ? 1 : 0
  backend       = vault_mount.database[0].path
  name          = "postgres-langflow"
  allowed_roles = [var.database_langflow_role_name, var.database_langflow_ide_static_role, var.database_langflow_metrics_static_role]

  postgresql {
    connection_url = "postgres://{{username}}:{{password}}@${local.database_langflow_host}:${local.database_langflow_port}/${local.database_langflow_name}?sslmode=verify-full&sslrootcert=${local.database_langflow_secret_mount_path}/ca.crt&sslcert=${local.database_langflow_secret_mount_path}/tls.crt&sslkey=${local.database_langflow_secret_mount_path}/tls.key"
    max_open_connections = 100
    max_idle_connections = 10
    max_connection_lifetime = 0
    disable_escaping = true
    username = "postgres"
    password = local.database_langflow_temp_password # Use Langflow temp password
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
  username            = local.database_sso_username
  rotation_period     = var.database_sso_static_role_rotation_period
  rotation_statements = ["ALTER USER \"{{name}}\" WITH PASSWORD '{{password}}';"]
}

# Create a static role for Metrics database user in Vault for PostgreSQL SSO
resource "vault_database_secret_backend_static_role" "postgresql_sso_metrics" {
  count   = var.configure_sso_database ? 1 : 0
  backend             = vault_mount.database[0].path
  name                = var.database_sso_metrics_static_role
  db_name             = vault_database_secret_backend_connection.postgres_sso[0].name
  username            = local.database_sso_metrics_username
  rotation_period     = var.database_sso_static_role_rotation_period
  rotation_statements = ["ALTER USER \"{{name}}\" WITH PASSWORD '{{password}}';"]
}

# Create a role to manage dynamic credentials in Vault for PostgreSQL Langflow
resource "vault_database_secret_backend_role" "postgresql_langflow" {
  count   = var.configure_langflow_database ? 1 : 0
  backend    = vault_mount.database[0].path
  name       = var.database_langflow_role_name
  db_name    = vault_database_secret_backend_connection.postgres_langflow[0].name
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
  default_ttl = var.database_langflow_role_default_ttl
  max_ttl     = var.database_langflow_role_max_ttl
  credential_type = "password"
  credential_config = {
    password_policy = local.password_policy
  }
}

# Create a static role for Langflow IDE database user in Vault for PostgreSQL Langflow
resource "vault_database_secret_backend_static_role" "postgresql_langflow_ide" {
  count   = var.configure_langflow_database ? 1 : 0
  backend             = vault_mount.database[0].path
  name                = var.database_langflow_ide_static_role
  db_name             = vault_database_secret_backend_connection.postgres_langflow[0].name
  username            = local.database_langflow_username
  rotation_period     = var.database_langflow_static_role_rotation_period
  rotation_statements = ["ALTER USER \"{{name}}\" WITH PASSWORD '{{password}}';"]
}

# Create a static role for Metrics database user in Vault for PostgreSQL Langflow
resource "vault_database_secret_backend_static_role" "postgresql_langflow_metrics" {
  count   = var.configure_langflow_database ? 1 : 0
  backend             = vault_mount.database[0].path
  name                = var.database_langflow_metrics_static_role
  db_name             = vault_database_secret_backend_connection.postgres_langflow[0].name
  username            = local.database_langflow_metrics_username
  rotation_period     = var.database_langflow_static_role_rotation_period
  rotation_statements = ["ALTER USER \"{{name}}\" WITH PASSWORD '{{password}}';"]
}
