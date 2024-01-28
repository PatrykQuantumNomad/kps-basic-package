/**
 * Outputs for external secrets configuration.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

output "database_sso_tls_secret_name" {
  value = var.vault_database_sso_tls_secret_name
  description = "Name of the secret that contians the TLS for PostgreSQL in SSO namespace."
}
