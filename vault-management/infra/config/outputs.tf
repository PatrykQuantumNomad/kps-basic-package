/*
 * Outputs for Vault config.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

output "generic_kubernetes_vault_auth_role_name" {
  value       = vault_kubernetes_auth_backend_role.kube_role_config.role_name
  description = "Name of Vault Kubernetes Auth role."
}

output "vault_kv_2_path" {
  value       = vault_mount.kv-v2.path
  description = "Vault Key/Value 2 path."
}
