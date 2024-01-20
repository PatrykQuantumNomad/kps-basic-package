/**
 * Main resources for replicator deployment.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

 locals {
  namespace = data.terraform_remote_state.gke_man.outputs.kubert_security_namespace

  webhook_cert_config = {
    "webhook": {
      "certManager": {
        "cert": {
          "create": true
          "issuerRef": {
            "group": "cert-manager.io"
            "kind": "Issuer"
            "name": kubernetes_manifest.external_secret_ca_certs.manifest.metadata.name
          }
          "duration": var.cert_duration
          "renewBefore": var.cert_renew
        }
      }
    }
  }
 }

# Create selfsigned issuer
resource "kubernetes_manifest" "selfsigned_issuer" {
  manifest = {
    "apiVersion" = "cert-manager.io/v1"
    "kind" = "Issuer"
    "metadata" = {
      "name" = "external-secret-self-signed"
      "namespace" = local.namespace
    }
    "spec" = {
      "selfSigned" = {}
    }
  }
}

# Create certificate authoritiy
resource "kubernetes_manifest" "external_secret_ca_certs" {
  manifest = {
    "apiVersion" = "cert-manager.io/v1"
    "kind" = "Certificate"
    "metadata" = {
      "name" = "selfsigned-external-secret-ca"
      "namespace" = local.namespace
    }
    "spec" = {
      "isCA" = true
      "commonName" = "External Secret CA"
      "secretName" = "external-secret-ca-tls"
      "subject" = var.cert_subject
      "duration" = "87660h0m0s" # 10 years
      "privateKey" = {
        "algorithm" = "ECDSA"
        "size" = 256
      }
      "issuerRef" = {
        "group" = "cert-manager.io"
        "kind" = "Issuer"
        "name" = "external-secret-self-signed"
      }
    }
  }
}



# Deploy external secrets chart
resource "helm_release" "external_secrets" {
  repository       = "https://charts.external-secrets.io"
  chart            = "external-secrets"

  name             = var.chart_release_name
  version          = var.chart_version
  namespace        = data.terraform_remote_state.gke_man.outputs.kubert_security_namespace

  values = [
    "${file("values.yaml")}",
    yamlencode({resources=var.resources}),
    yamlencode(local.webhook_cert_config),
    yamlencode({webhook={resources=var.webhook_resources}})
  ]

  set {
    name = "replicaCount"
    value =  var.replica_count
  }

  set {
    name = "webhook.replicaCount"
    value =  var.replica_count_webhook
  }
}
