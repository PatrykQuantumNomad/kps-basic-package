/*
 * Outputs for Keycloak bootstrap.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

output "kc_terraform_client_name" {
  value = var.terraform_client_id
  description = "Keycloak client name for the Terraform admin client."
}

output "kc_kv_terraform_client_path" {
  value = var.keycloak_client_terraform_path
  description = "Vault KV path to Terraform admin client credentials"
}
