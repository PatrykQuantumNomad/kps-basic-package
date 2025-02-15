/**
 * Main resources for Vault config.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {
  namespace = data.terraform_remote_state.gke_man.outputs.kubert_security_namespace
  password_policy = data.terraform_remote_state.vault_bootstrap.outputs.password_policy
  vault_tls_secret_name  = data.terraform_remote_state.vault.outputs.vault_client_tls_secret_name

  generic_pod_policy = templatefile("${path.module}/generic_pod_policy.tpl", {
    configure_sso_database = var.configure_sso_database
    vault_mount = {
      kv_v2 = {
        path = vault_mount.kv_v2.path
      }
      pki = {
        path = vault_mount.pki.path
      }
      pki_intermediate_databases = {
        path = vault_mount.pki_intermediate_databases.path
      }
      database = {
        path = var.configure_sso_database ? vault_mount.database[0].path : ""
      }
    }
  })
}

# Configure Vault provider
# The credentials are expected to be set as ENV vars.
provider "vault" {
  address      = data.terraform_remote_state.vault.outputs.vault_internal_ingress_url
  auth_login_userpass {
    mount="userpass"
  }
}

# # Configure audit
# resource "vault_audit" "file" {
#   type        = "file"
#   description = "Push audit to mounted volume."
#   local       = true
#   options = {
#     file_path = "/vault/audit/vault_audit.log"
#   }
# }

# This is configured only for dev and testing, to allow log exportes to read the logs
resource "vault_audit" "stdout" {
  type        = "file"
  description = "Push audit to stdout."
  local       = true
  options = {
    file_path = "stdout"
    format = "json"
  }
}

# Enable KV Secret Engine
resource "vault_mount" "kv_v2" {
  type        = "kv-v2"
  path        = var.kv_2_path
  options     = { version = "2" }
  description = "Key/Value version 2 secret engine mount."
}


# Configure kubernetes authentication

# Enable Kubernetes Auth backend
resource "vault_auth_backend" "kubernetes" {
  type = "kubernetes"
}

# Configure kubernetes Auth backend
resource "vault_kubernetes_auth_backend_config" "backend_config" {
  backend                = vault_auth_backend.kubernetes.path
  kubernetes_host        = "https://${data.google_container_cluster.cluster.private_cluster_config[0].private_endpoint}"
}

# Create pod policy to be used by kube auth
resource "vault_policy" "generic_pod_policy" {
  name   = "generic_kuberntes_pod_policy"
  policy = local.generic_pod_policy
}

# Create kubernetes Auth backend role
resource "vault_kubernetes_auth_backend_role" "kube_role_config" {
  backend                          = vault_auth_backend.kubernetes.path
  role_name                        = var.kube_vault_auth_role_name
  bound_service_account_names      = ["*"]
  bound_service_account_namespaces = ["*"]
  token_ttl                        = var.kube_auth_token_ttl
  token_policies                   = ["${vault_policy.generic_pod_policy.name}"]
}

module "conditional_output_sso" {
  source                          = "./modules/conditional_output"

  vault_database_static_role_path_rest = "${vault_mount.database[0].path}/static-creds/${vault_database_secret_backend_static_role.postgresql_sso_keycloak[0].name}"
  vault_database_metrics_static_role_path_rest = "${vault_mount.database[0].path}/static-creds/${vault_database_secret_backend_static_role.postgresql_sso_metrics[0].name}"
  count = var.configure_sso_database ? 1 : 0
}

module "conditional_output_langflow" {
  source                          = "./modules/conditional_output"

  vault_database_static_role_path_rest = "${vault_mount.database[0].path}/static-creds/${vault_database_secret_backend_static_role.postgresql_langflow_ide[0].name}"
  vault_database_metrics_static_role_path_rest = "${vault_mount.database[0].path}/static-creds/${vault_database_secret_backend_static_role.postgresql_langflow_metrics[0].name}"
  count = var.configure_langflow_database ? 1 : 0
}
