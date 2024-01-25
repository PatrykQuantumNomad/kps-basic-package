/**
 * Main resource for external secrets configuration.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {
  namespace = data.terraform_remote_state.gke_man.outputs.kubert_security_namespace
  vault_linkerd_generator_name = "vault-linkerd-pki"
}

resource "kubernetes_manifest" "vault_pki_generator" {
  manifest = {
    "apiVersion" = "generators.external-secrets.io/v1alpha1"
    "kind" = "VaultDynamicSecret"
    "metadata" = {
      "name" = local.vault_linkerd_generator_name
      "namespace" = local.namespace
    }
    "spec" = {
      "method" = "POST"
      "path" = data.terraform_remote_state.vault_config.outputs.vault_pki_linkerd_intermediate_issuer_role_path
      "parameters" = {
        "common_name" = "identity.${local.namespace}.cluster.local"
        "format" = "pem"
        "private_key_format" = "pem"
        "ttl" = var.vault_linkerd_cert_ttl
      }
      "provider" = {
        "server" = data.terraform_remote_state.vault.outputs.vault_url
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
            "role" = data.terraform_remote_state.vault_config.outputs.generic_kubernetes_vault_auth_role_name
            "mountPath" = data.terraform_remote_state.vault_config.outputs.vault_kubernetes_path
          }
        }
      }
    }
  }
}

resource "kubernetes_manifest" "vault_pki_external_secret" {
  manifest = {
    "apiVersion" = "external-secrets.io/v1beta1"
    "kind" = "ExternalSecret"
    "metadata" = {
      "name" = local.vault_linkerd_generator_name
      "namespace" = local.namespace
    }
    "spec" = {
      "refreshInterval" = "24h" # once a day
      "target" = {
        "name" = var.vault_linkerd_issuer_cert_secret_name
        "template" = {
          "type" = "kubernetes.io/tls"
          "data" = {
            "tls.crt" = "{{ .certificate }}"
            "tls.key" = "{{ .private_key }}"
            "ca.crt"  = "{{ .issuing_ca }}"
          }
        }
      }
      "dataFrom" = [{
        "sourceRef" = {
          "generatorRef" = {
            "apiVersion" = "generators.external-secrets.io/v1alpha1"
            "kind" = "VaultDynamicSecret"
            "name" = local.vault_linkerd_generator_name
          }
        }
      }]
    }
  }
}
