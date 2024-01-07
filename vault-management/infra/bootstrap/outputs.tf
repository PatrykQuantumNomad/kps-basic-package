/**
 * Outputs for Vault bootstrap.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

output "terraform_user" {
  description = "Vault terrafrom user."
  value = var.terraform_user
}

output "password_policy" {
  description = "Vault password policy."
  value = var.password_policy
}

output "terraform_user_sm" {
  description = "Vault terraform user secret manager name."
  value       = var.terraform_user_secret_name
}

output "terrafrom_user_password_sm" {
  description = "Vault terraform user password secret manager name."
  value       = var.terraform_password_secret_name
}
