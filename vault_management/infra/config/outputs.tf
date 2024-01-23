/*
 * Outputs for Vault config.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

output "vault_kubernetes_path" {
  description = "Vault Kubernetes auth mount path."
  value = vault_auth_backend.kubernetes.path
}

output "generic_kubernetes_vault_auth_role_name" {
  value       = vault_kubernetes_auth_backend_role.kube_role_config.role_name
  description = "Name of Vault Kubernetes Auth role."
}

output "vault_kv_2_path" {
  value       = vault_mount.kv_v2.path
  description = "Vault Key/Value 2 path."
}

output "vault_pki_linkerd_intermediate_issuer_role_path" {
  value = "${vault_mount.pki_intermediate_linkerd.path}/issuer/${vault_pki_secret_backend_issuer.intermediate_linkerd.issuer_ref}/issue/${vault_pki_secret_backend_role.intermediate_role_linkerd.name}"
  description = "PKI Linkerd intermediate certificate issuer role path."
}
