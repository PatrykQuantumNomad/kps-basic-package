/**
 * Main resources for Linkerd.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {
  namespace = data.terraform_remote_state.gke_man.outputs.kubert_security_namespace
}

# Deploy linkerd crd chart
resource "helm_release" "linkerd_crd" {
  repository       = "https://helm.linkerd.io/stable"
  chart            = "linkerd-crd"

  name             = var.chart_release_name_crd
  version          = var.chart_version_crd
  namespace        = data.terraform_remote_state.gke_man.outputs.kubert_security_namespace
}

# Retrieve issuer tls ca
data "kubernetes_secret" "issuer_tls" {
  metadata {
    name = "linkerd-identity-issuer"
    namespace = local.namespace
  }
}

# Create selfsigned issuer
resource "kubernetes_manifest" "selfsigned_issuer" {
  manifest = {
    "apiVersion" = "cert-manager.io/v1"
    "kind" = "Issuer"
    "metadata" = {
      "name" = "linkerd-secret-self-signed"
      "namespace" = local.namespace
    }
    "spec" = {
      "selfSigned" = {}
    }
  }
}

# Create certificate authoritiy
resource "kubernetes_manifest" "linkerd_secret_ca_certs" {
  manifest = {
    "apiVersion" = "cert-manager.io/v1"
    "kind" = "Certificate"
    "metadata" = {
      "name" = "selfsigned-linkerd-ca"
      "namespace" = local.namespace
    }
    "spec" = {
      "isCA" = true
      "commonName" = "Linkerd Secret CA"
      "secretName" = "linkerd-secret-ca-tls"
      "subject" = var.cert_subject
      "duration" = "87660h0m0s" # 10 years
      "privateKey" = {
        "algorithm" = "ECDSA"
        "size" = 256
      }
      "issuerRef" = {
        "group" = "cert-manager.io"
        "kind" = "Issuer"
        "name" = "linkerd-secret-self-signed"
      }
    }
  }
}

# Create Cert Issuer
resource "kubernetes_manifest" "cert_issuer" {
  manifest = {
    "apiVersion" = "cert-manager.io/v1"
    "kind" = "Issuer"
    "metadata" = {
      "name" = "linkerd-issuer"
      "namespace" = local.namespace
    }
    "spec" = {
      "ca" = {
        "secretName" = "selfsigned-linkerd-ca"
      }
    }
  }
}

# Create Cert for proxy injector
resource "kubernetes_manifest" "proxy_cert" {
  manifest = {
    "apiVersion" = "cert-manager.io/v1"
    "kind" = "Certificate"
    "metadata" = {
      "name" = "linkerd-proxy-injector"
      "namespace" = local.namespace
    }
    "spec" = {
      "commonName" = format("linkerd-proxy-injector.%s.svc",local.namespace)
      "secretName" = "linkerd-proxy-injector-k8s-tls"
      "subject" = var.cert_subject
      "duration" = "8760h0m0s" # 365 days
      "renewBefore" = "7008h0m0s" # 292 days
      "dnsNames" = [
        "linkerd-proxy-injector",
        format("linkerd-proxy-injector.%s",local.namespace),
        format("linkerd-proxy-injector.%s.svc",local.namespace),
        format("linkerd-proxy-injector.%s.svc.cluster.local",local.namespace),
      ]
      "issuerRef" = {
        "name" = "linkerd-issuer"
        "kind" = "Issuer"
      }
      "secretTemplate" = {
        "annotations" = {
          "cert-manager.io/allow-direct-injection" = "true"
        }
      }
    }
  }
}

# Create Cert for profile validator
resource "kubernetes_manifest" "profile_cert" {
  manifest = {
    "apiVersion" = "cert-manager.io/v1"
    "kind" = "Certificate"
    "metadata" = {
      "name" = "linkerd-profile-validator"
      "namespace" = local.namespace
    }
    "spec" = {
      "commonName" = format("linkerd-sp-validator.%s.svc",local.namespace)
      "secretName" = "linkerd-sp-validator-k8s-tls"
      "subject" = var.cert_subject
      "duration" = "8760h0m0s" # 365 days
      "renewBefore" = "7008h0m0s" # 292 days
      "dnsNames" = [
        "linkerd-sp-validator",
        format("linkerd-sp-validator.%s",local.namespace),
        format("linkerd-sp-validator.%s.svc",local.namespace),
        format("linkerd-sp-validator.%s.svc.cluster.local",local.namespace),
      ]
      "issuerRef" = {
        "name" = "linkerd-issuer"
        "kind" = "Issuer"
      }
      "secretTemplate" = {
        "annotations" = {
          "cert-manager.io/allow-direct-injection" = "true"
        }
      }
    }
  }
}

# Create Cert for policy validator
resource "kubernetes_manifest" "policy_cert" {
  manifest = {
    "apiVersion" = "cert-manager.io/v1"
    "kind" = "Certificate"
    "metadata" = {
      "name" = "linkerd-policy-validator"
      "namespace" = local.namespace
    }
    "spec" = {
      "commonName" = format("linkerd-policy-validator.%s.svc",local.namespace)
      "secretName" = "linkerd-policy-validator-k8s-tls"
      "subject" = var.cert_subject
      "duration" = "8760h0m0s" # 365 days
      "renewBefore" = "7008h0m0s" # 292 days
      "dnsNames" = [
        "linkerd-policy-validator",
        format("linkerd-policy-validator.%s",local.namespace),
        format("linkerd-policy-validator.%s.svc",local.namespace),
        format("linkerd-policy-validator.%s.svc.cluster.local",local.namespace),
      ]
      "issuerRef" = {
        "name" = "linkerd-issuer"
        "kind" = "Issuer"
      }
      "secretTemplate" = {
        "annotations" = {
          "cert-manager.io/allow-direct-injection" = "true"
        }
      }
    }
  }
}

# Deploy linkerd control plane chart
resource "helm_release" "linkerd_control_plane" {
  depends_on       =  [ data.kubernetes_secret.issuer_tls,
                        kubernetes_manifest.proxy_cert,
                        kubernetes_manifest.policy_cert,
                        kubernetes_manifest.profile_cert
                      ]
  repository       = "https://helm.linkerd.io/stable"
  chart            = "linkerd-control-plane"

  name             = var.chart_release_name_control_plane
  version          = var.chart_version_control_plane
  namespace        = local.namespace
  timeout          = 1200

  # helm values
  values = [
    "${file("values.yaml")}",
    yamlencode({proxy={resources=var.proxy_resources}}),
    yamlencode({proxyInit={resources=var.proxy_init_resources}}),
    yamlencode({proxyInjectorResources={resource=var.proxy_injector_resources}}),
    yamlencode({destinationResources={resource=var.destination_resources}}),
    yamlencode({spValidatorResources={resource=var.sp_validator_resources}}),
    yamlencode({policyController={resource=var.policy_controller_resources}}),
    yamlencode({heartbeatResources={resource=var.heartbeat_resources}}),
    yamlencode({identityResources={resource=var.identity_resources}})
  ]

  set {
    name  = "controllerReplicas"
    value = var.cp_replicas
  }

  set_sensitive {
    name  = "identityTrustAnchorsPEM"
    value = "${data.kubernetes_secret.issuer_tls.data["ca.crt"]}"
  }

  set {
    name  = "proxyInjector.injectCaFromSecret"
    value = "${local.namespace}/linkerd-proxy-injector-k8s-tls"
  }
  set {
    name  = "profileValidator.injectCaFromSecret"
    value = "${local.namespace}/linkerd-sp-validator-k8s-tls"
  }
  set {
    name  = "policyValidator.injectCaFromSecret"
    value = "${local.namespace}/linkerd-policy-validator-k8s-tls"
  }


}
