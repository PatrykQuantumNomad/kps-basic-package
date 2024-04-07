/*
 * Outputs for Keycloak deployment.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

output "keycloak_admin_username" {
  description = "Keycloak admin username"
  value = var.admin_username
}

output "keycloak_domain" {
  description = "Keycloak public domain"
  value = var.keycloak_domain
}
