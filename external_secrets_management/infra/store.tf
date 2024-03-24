/**
 * SecretStore Configuration for External Secrets in Kubernetes with Vault Backend
 *
 * Copyright 2024 Translucent Computing Inc.
 */

# SecretStore resource defining Vault as the backend for external secrets
# This configuration establishes a SecretStore custom resource in Kubernetes, named after
# the variable `vault_secret_store_name`. It specifies Vault as the backend, including connection
# details like the Vault server URL, the path where secrets are stored, and the Vault KV secrets
# engine version. Additionally, it configures TLS settings for secure communication with Vault and
# sets up Kubernetes authentication for Vault, using the role and mount path specified in the
# outputs of the Vault Terraform configuration.
resource "kubernetes_manifest" "vault_secret_store" {
  manifest = {
    "apiVersion" = "external-secrets.io/v1beta1"
    "kind" = "SecretStore"
    "metadata" = {
      # This name is used in ExternalSecret resources to reference this SecretStore.
      "name" = local.vault_secret_store_name
      "namespace" = local.namespace_sso
    }
    "spec" = {
      "provider" = {
        "vault" = {
          # URL of the Vault server. This is where External Secrets will connect to fetch secrets.
          "server" = data.terraform_remote_state.vault.outputs.vault_url
          # Path in Vault where the KV secrets engine is mounted. This path is used by External Secrets to locate secrets.
          "path" = data.terraform_remote_state.vault_config.outputs.vault_kv_2_path
          "version" = "v2"
          "caProvider" = {
            "name" = data.terraform_remote_state.vault.outputs.vault_client_tls_secret_name
            "key"  = "ca.crt"
            "type" = "Secret"
          }
          "tls" = {
            "certSecretRef" = {
              "name" = data.terraform_remote_state.vault.outputs.vault_client_tls_secret_name
              "key"  = "tls.crt"
            }
            "keySecretRef" = {
              "name" = data.terraform_remote_state.vault.outputs.vault_client_tls_secret_name
              "key"  = "tls.key"
            }
          }
          "auth" = {
            "kubernetes" = {
              # Name of the Vault role associated with the Kubernetes service account. This role dictates the permissions for accessing secrets.
              "role" = data.terraform_remote_state.vault_config.outputs.generic_kubernetes_vault_auth_role_name
              # Path where the Kubernetes authentication method is mounted in Vault. This path is used for logging in to Vault.
              "mountPath" = data.terraform_remote_state.vault_config.outputs.vault_kubernetes_path
            }
          }
        }
      }
    }
  }
}
