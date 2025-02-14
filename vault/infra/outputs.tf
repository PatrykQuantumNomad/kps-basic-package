/**
 * Outputs for Vault deployment.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

output "vault_cert_namespace_label_selector_key" {
  value       = var.vault_cert_namespace_label_selector.key
  description = "Namespace label key used to replicate the Vault client certificate"
}

output "vault_cert_namespace_label_selector_value" {
  value       = var.vault_cert_namespace_label_selector.value
  description = "Namespace label value used to replicate the Vault client certificate"
}

output "vault_injector_namespace_label_selector_key" {
  value =  var.vault_injector_namespace_label_selector.key
  description = "Namespace lable key to allow Vault injector."
}

output "vault_injector_namespace_label_selector_value" {
  value =  var.vault_injector_namespace_label_selector.value
  description = "Namespace lable value to allow Vault injector."
}

output "vault_client_tls_secret_name" {
  value       = var.vault_client_cert_secret_name
  description = "Vault Client TLS secret name."
}

output "vault_root_token_secret_name" {
  description = "Name of the secret in secert manager that stores the root token for Vault."
  value       = var.vault_root_token_secret_name
}

output "vault_domain" {
  value       = "${var.fullname_override}.${local.namespace}.svc.cluster.local"
  description = "Vault domain in the cluster"
}

output "vault_active_domain" {
  value       = "${var.fullname_override}-active.${local.namespace}.svc.cluster.local"
  description = "Vault domain for the active service in the cluster"
}

output "vault_url" {
  value       = "https://${var.fullname_override}.${local.namespace}.svc.cluster.local:8200"
  description = "Vault URL in the cluster"
}

output "vault_target" {
  value       = "${var.fullname_override}.${local.namespace}.svc.cluster.local:8200"
  description = "Vault URL in the cluster without HTTP schema"
}

output "vault_target_active" {
  value       = "${var.fullname_override}-active.${local.namespace}.svc.cluster.local:8200"
  description = "Vault Active URL in the cluster without HTTP schema"
}

output "vault_internal_ingress_url" {
  value       = "https://${data.terraform_remote_state.vpc.outputs.gke_internal_ingress_ip.address}:8200"
  description = "Vault URL for the internal load balancer."
}

output "vault_mount_path_database_sso_secret" {
  value       = var.configure_sso_database ? module.conditional_output_sso[0].vault_mount_path_database_secret : null
  description = "Mount path for the database SSO secret."
}

output "vault_mount_path_database_langflow_secret" {
  value       = var.configure_langflow_database ? module.conditional_output_langflow[0].vault_mount_path_database_secret : null
  description = "Mount path for the database Langflow secret."
}
