/**
 * Outputs for postgresql deployment.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

output "temp_password" {
  description = "Temporary root password for postgresql."
  value       = var.auth_config_temp_password
}

output "database_name" {
  description = "Name of the SSO database."
  value       = var.database_name
}
