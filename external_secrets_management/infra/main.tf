locals {
  namespace = data.terraform_remote_state.gke_man.outputs.kubert_security_namespace
}

resource "kubernetes_manifest" "vault_pki_generator" {
  manifest = {
    "apiVersion" = "generators.external-secrets.io/v1alpha1"
    "kind" = "VaultDynamicSecret"
    "metadata" = {
      "name" = "vault-linkerd-pki"
      "namespace" = local.namespace
    }
    "spec" = {
      "method" = "POST"
      "path" = "${vault_mount.pki_intermediate_linkerd.path}/sign/${vault_pki_secret_backend_role.intermediate_role_linkerd.name}"
      "parameters" = {
        "common_name" = "localhost"
        "ip_sans" = "127.0.0.1,127.0.0.11"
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
            "role" = vault_kubernetes_auth_backend_role.kube_role_config.name
            "mountPath" = vault_auth_backend.kubernetes.path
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
      "name" = "pki-example-com"
      "namespace" = local.namespace
    }
    "spec" = {
      "refreshInterval" = "768h"
      "target" = {
        "name" = "pki-example-com"
      }
      "dataFrom" = [{
        "sourceRef" = {
          "generatorRef" = {
            "apiVersion" = "generators.external-secrets.io/v1alpha1"
            "kind" = "VaultDynamicSecret"
            "name" = "pki-example"
          }
        }
      }]
    }
 }
}
