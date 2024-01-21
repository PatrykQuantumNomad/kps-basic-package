locals {
  namespace = data.terraform_remote_state.gke_man.outputs.kubert_security_namespace
}

resource "kubernetes_manifest" "selfsigned_issuer" {
  manifest = {
    "apiVersion" = "external-secrets.io/v1beta1"
    "kind" = "SecretStore"
    "metadata" = {
      "name" = "vault-pki"
      "namespace" = local.namespace
    }
    "spec" = {
      "provider" = {
        "vault" = {
          "server" = data.terraform_remote_state.vault.outputs.vault_url
        }
      }
    }
  }
}


apiVersion: external-secrets.io/v1beta1
kind: SecretStore
metadata:
  name: vault-backend
spec:
  provider:
    vault:
      server: "http://my.vault.server:8200"
      path: "secret"
      # Version is the Vault KV secret engine version.
      # This can be either "v1" or "v2", defaults to "v2"
      version: "v2"
      auth:
        # points to a secret that contains a vault token
        # https://www.vaultproject.io/docs/auth/token
        tokenSecretRef:
          name: "vault-token"
          key: "token"

apiVersion: external-secrets.io/v1beta1
kind: ExternalSecret
metadata:
  name: vault-example
spec:
  refreshInterval: "15s"
  secretStoreRef:
    name: vault-backend
    kind: SecretStore
  target:
    name: example-sync
  data:
  - secretKey: foobar
    remoteRef:
      key: foo
      property: my-value

  # metadataPolicy to fetch all the labels in JSON format
  - secretKey: tags
    remoteRef:
      metadataPolicy: Fetch
      key: foo

  # metadataPolicy to fetch a specific label (dev) from the source secret
  - secretKey: developer
    remoteRef:
      metadataPolicy: Fetch
      key: foo
      property: dev
