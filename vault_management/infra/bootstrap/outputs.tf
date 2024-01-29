/**
 * Outputs for Vault bootstrap.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

output "password_policy" {
  description = "Vault password policy."
  value = var.password_policy
}
