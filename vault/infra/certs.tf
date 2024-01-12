/*
    Deploying Cert Issuers and Certs for Vault TLS

    Copyright 2024 Translucent Computing Inc
*/

locals {
  vault_cert_issuer_name = "vault-ca-issuer"
  atlantis_ip = data.terraform_remote_state.atlantis.outputs.atlantis_vm_details["ip_address"]
}

# Create selfsigned issuer
resource "kubernetes_manifest" "selfsigned_issuer" {
  manifest = {
    "apiVersion" = "cert-manager.io/v1"
    "kind" = "Issuer"
    "metadata" = {
      "name" = "vault-self-signed"
      "namespace" = local.namespace
    }
    "spec" = {
      "selfSigned" = {}
    }
  }
}

# Create certificate authoritiy
resource "kubernetes_manifest" "vault_ca_certs" {
  manifest = {
    "apiVersion" = "cert-manager.io/v1"
    "kind" = "Certificate"
    "metadata" = {
      "name" = "selfsigned-vault-ca"
      "namespace" = local.namespace
    }
    "spec" = {
      "isCA" = true
      "commonName" = "Vault CA"
      "secretName" = "vault-ca-tls"
      "subject" = var.cert_subject
      "duration" = "87660h0m0s" # 10 years
      "privateKey" = {
        "algorithm" = "ECDSA"
        "size" = 256
      }
      "issuerRef" = {
        "group" = "cert-manager.io"
        "kind" = "Issuer"
        "name" = "vault-self-signed"
      }
    }
  }
}

# Creatr Cert Issuer
resource "kubernetes_manifest" "cert_issuer" {
  manifest = {
    "apiVersion" = "cert-manager.io/v1"
    "kind" = "Issuer"
    "metadata" = {
      "name" = local.vault_cert_issuer_name
      "namespace" = local.namespace
    }
    "spec" = {
      "ca" = {
        "secretName" = "vault-ca-tls"
      }
    }
  }
}

# Create Cert for Vault server
resource "kubernetes_manifest" "vault_server_certs" {
  manifest = {
    "apiVersion" = "cert-manager.io/v1"
    "kind" = "Certificate"
    "metadata" = {
      "name" = var.vault_server_cert_name
      "namespace" = local.namespace
    }
    "spec" = {
      "commonName" = format("%s.%s.svc",var.fullname_override,local.namespace)
      "secretName" = var.vault_server_cert_secret_name
      "subject" = var.cert_subject
      "duration" = var.vault_server_cert_duration
      "renewBefore" = var.vault_server_cert_renew_before
      "ipAddresses" = [
        "127.0.0.1",
        "${local.atlantis_ip}",
        "${data.terraform_remote_state.vpc.outputs.gke_internal_ingress_ip.address}"
      ]
      "dnsNames" = [
        format("%s",var.fullname_override),
        format("%s.%s",var.fullname_override,local.namespace),
        format("%s.%s.svc",var.fullname_override,local.namespace),
        format("%s.%s.svc.cluster.local",var.fullname_override,local.namespace),
        format("%s-active",var.fullname_override),
        format("%s-active.%s",var.fullname_override,local.namespace),
        format("%s-active.%s.svc",var.fullname_override,local.namespace),
        format("%s-active.%s.svc.cluster.local",var.fullname_override,local.namespace),
        format("%s-standby",var.fullname_override),
        format("%s-standby.%s",var.fullname_override,local.namespace),
        format("%s-standby.%s.svc",var.fullname_override,local.namespace),
        format("%s-standby.%s.svc.cluster.local",var.fullname_override,local.namespace),
      ]
      "issuerRef" = {
        "name" = local.vault_cert_issuer_name
        "kind" = "Issuer"
      }
    }
  }
}

# Create Vault injector certificate
resource "kubernetes_manifest" "vault_injector_certs" {
  manifest = {
    "apiVersion" = "cert-manager.io/v1"
    "kind" = "Certificate"
    "metadata" = {
      "name" = var.vault_injector_cert_name
      "namespace" = local.namespace
    }
    "spec" = {
      "commonName" = format("%s-injector.%s.svc",var.fullname_override,local.namespace)
      "secretName" = var.vault_injector_cert_secret_name
      "subject" = var.cert_subject
      "duration" = var.vault_injector_cert_duration
      "renewBefore" = var.vault_injector_cert_renew_before
      "dnsNames" = [
        format("%s-agent-injector-svc",var.fullname_override),
        format("%s-agent-injector-svc.%s",var.fullname_override,local.namespace),
        format("%s-agent-injector-svc.%s.svc",var.fullname_override,local.namespace),
        format("%s-agent-injector-svc.%s.svc.cluster.local",var.fullname_override,local.namespace),
      ]
      "issuerRef" = {
        "name" = local.vault_cert_issuer_name
        "kind" = "Issuer"
      }
    }
  }
}

# Create client certs
resource "kubernetes_manifest" "vault_client_certs" {
  manifest = {
    "apiVersion" = "cert-manager.io/v1"
    "kind" = "Certificate"
    "metadata" = {
      "name" = var.vault_client_cert_name
      "namespace" = local.namespace
    }
    "spec" = {
      "commonName" = format("%s.%s.svc",var.fullname_override,local.namespace)
      "secretName" = var.vault_client_cert_secret_name
      "subject" = var.cert_subject
      "duration" = var.vault_client_cert_duration
      "renewBefore" = var.vault_client_cert_renew_before
      "ipAddresses" = [
        "${local.atlantis_ip}",
        "${data.terraform_remote_state.vpc.outputs.gke_internal_ingress_ip.address}"
      ]
      "dnsNames" = [
        format("%s",var.fullname_override),
        format("%s.%s",var.fullname_override,local.namespace),
        format("%s.%s.svc",var.fullname_override,local.namespace),
        format("%s.%s.svc.cluster.local",var.fullname_override,local.namespace),
        format("%s-active",var.fullname_override),
        format("%s-active.%s",var.fullname_override,local.namespace),
        format("%s-active.%s.svc",var.fullname_override,local.namespace),
        format("%s-active.%s.svc.cluster.local",var.fullname_override,local.namespace),
        format("%s-standby",var.fullname_override),
        format("%s-standby.%s",var.fullname_override,local.namespace),
        format("%s-standby.%s.svc",var.fullname_override,local.namespace),
        format("%s-standby.%s.svc.cluster.local",var.fullname_override,local.namespace),
      ]
      "issuerRef" = {
        "name" = local.vault_cert_issuer_name
        "kind" = "Issuer"
      }
      "secretTemplate" = {
        "annotations" = {
          "replicator.v1.mittwald.de/replication-allowed" = "true"
          "replicator.v1.mittwald.de/replicate-to-matching" = "${var.vault_cert_namespace_label_selector.key}=${var.vault_cert_namespace_label_selector.value}"
        }
      }
    }
  }
}
