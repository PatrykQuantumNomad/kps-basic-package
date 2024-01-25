/**
 * Prep main resources for Linkerd.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {
  namespace = data.terraform_remote_state.gke_man.outputs.kubert_security_namespace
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
        "secretName" = "linkerd-secret-ca-tls"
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
    }
  }
}


# Create certificate authoritiy for trust anchor
resource "kubernetes_manifest" "linkerd_trust_anchor_ca_certs" {
  manifest = {
    "apiVersion" = "cert-manager.io/v1"
    "kind" = "Certificate"
    "metadata" = {
      "name" = "linkerd-trust-anchor"
      "namespace" = local.namespace
    }
    "spec" = {
      "isCA" = true
      "commonName" = "root.${local.namespace}.cluster.local"
      "secretName" = "linkerd-trust-anchor"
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

# Create Cert Issuer for trust store anchor
resource "kubernetes_manifest" "cert_trust_anchor_issuer" {
  manifest = {
    "apiVersion" = "cert-manager.io/v1"
    "kind" = "Issuer"
    "metadata" = {
      "name" = "linkerd-trust-anchor"
      "namespace" = local.namespace
    }
    "spec" = {
      "ca" = {
        "secretName" = "linkerd-trust-anchor"
      }
    }
  }
}

# Create certificate authoritiy for trust anchor
resource "kubernetes_manifest" "linkerd_identity_issuer_ca_certs" {
  manifest = {
    "apiVersion" = "cert-manager.io/v1"
    "kind" = "Certificate"
    "metadata" = {
      "name" = "linkerd-identity-issuer"
      "namespace" = local.namespace
    }
    "spec" = {
      "isCA" = true
      "commonName" = "identity.linkerd.cluster.local"
      "dnsNames" = ["identity.linkerd.cluster.local"]
      "secretName" = "linkerd-identity-issuer"
      "subject" = var.cert_subject
      "duration" = "48h0m0s" # 2 days
      "renewBefore" = "25h0m0s" # after 25 hours
      "privateKey" = {
        "algorithm" = "ECDSA"
        "size" = 256
      }
      "usages" = ["cert sign","crl sign","server auth","client auth"]
      "issuerRef" = {
        "group" = "cert-manager.io"
        "kind" = "Issuer"
        "name" = "linkerd-trust-anchor"
      }
    }
  }
}
