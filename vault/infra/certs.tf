/*
    Copyright 2022 Translucent Computing Inc

    Deploying Cert Issuers and Certs for Vault TLS
*/

# Create Cert CA
resource "kubernetes_manifest" "vault-ca-certs" {
  yaml_body = <<YAML
apiVersion: cert-manager.io/v1
kind: Certificate
metadata:
  name: ${var.cert_ca_name}
  namespace: ${data.kubernetes_namespace.security.metadata.0.name}
spec:
  isCA: true
  commonName: Vault CA
  secretName: ${var.cert_ca_secret_name}
  subject:
    organizations:
    - Translucent Computing Inc
    organizationalUnits:
    - TEKStack
  duration: ${var.cert_ca_duration}
  privateKey:
    algorithm: ECDSA
    size: 256
  issuerRef:
    name: ${data.terraform_remote_state.cert-manager.outputs.cluster_issuer_selfsigned_name}
    kind: ClusterIssuer
    group: cert-manager.io
YAML
}

# Creatr Cert Issuer
resource "kubernetes_manifest" "cert-issuer" {
  depends_on = [data.kubernetes_namespace.security]
  yaml_body  = <<YAML
apiVersion: cert-manager.io/v1
kind: Issuer
metadata:
  name: ${var.vault_cert_issuer_name}
  namespace: ${data.kubernetes_namespace.security.metadata.0.name}
spec:
  ca:
    secretName: ${var.cert_ca_secret_name}
YAML
}

# Create Cert for Vault server
resource "kubernetes_manifest" "vault-server-certs" {
  depends_on = [data.kubernetes_namespace.security]
  yaml_body  = <<YAML
apiVersion: cert-manager.io/v1
kind: Certificate
metadata:
  name: ${var.vault_server_cert_name}
  namespace: ${data.kubernetes_namespace.security.metadata.0.name}
spec:
  commonName: ${var.fullname_override}.${data.kubernetes_namespace.security.metadata.0.name}.svc
  secretName: ${var.vault_server_cert_secret_name}
  subject:
    organizations:
    - Translucent Computing Inc
    organizationalUnits:
    - TEKStack
  duration: ${var.vault_server_cert_duration}
  renewBefore: ${var.vault_server_cert_renew_before}
  ipAddresses:
  - 127.0.0.1
  dnsNames:
  - ${var.fullname_override}
  - ${var.fullname_override}.${data.kubernetes_namespace.security.metadata.0.name}
  - ${var.fullname_override}.${data.kubernetes_namespace.security.metadata.0.name}.svc
  - ${var.fullname_override}.${data.kubernetes_namespace.security.metadata.0.name}.svc.cluster.local
  - ${var.fullname_override}-active
  - ${var.fullname_override}-active.${data.kubernetes_namespace.security.metadata.0.name}
  - ${var.fullname_override}-active.${data.kubernetes_namespace.security.metadata.0.name}.svc
  - ${var.fullname_override}-active.${data.kubernetes_namespace.security.metadata.0.name}.svc.cluster.local
  - localhost
  issuerRef:
    name: ${var.vault_cert_issuer_name}
YAML
}
resource "kubernetes_manifest" "consul-ca-certs" {
  depends_on = [data.kubernetes_namespace.security]
  yaml_body  = <<YAML
apiVersion: cert-manager.io/v1
kind: Issuer
metadata:
  name: ${var.vault_injector_cert_issuer_name}
  namespace: ${data.kubernetes_namespace.security.metadata.0.name}
spec:
  ca:
    secretName: ${var.cert_ca_secret_name}
YAML
}

# Create Vault injector certificate
resource "kubernetes_manifest" "vault-injector-certs" {
  depends_on = [data.kubernetes_namespace.security]
  yaml_body  = <<YAML
apiVersion: cert-manager.io/v1
kind: Certificate
metadata:
  name: ${var.vault_injector_cert_name}
  namespace: ${data.kubernetes_namespace.security.metadata.0.name}
spec:
  commonName: ${var.fullname_override}-agent-injector-svc.${data.kubernetes_namespace.security.metadata.0.name}.svc
  secretName: ${var.vault_injector_cert_secret_name}
  subject:
    organizations:
    - Translucent Computing Inc
    organizationalUnits:
    - TEKSTack
  duration: ${var.vault_injector_cert_duration}
  renewBefore: ${var.vault_injector_cert_renew_before}
  dnsNames:
  - ${var.fullname_override}-agent-injector-svc
  - ${var.fullname_override}-agent-injector-svc.${data.kubernetes_namespace.security.metadata.0.name}
  - ${var.fullname_override}-agent-injector-svc.${data.kubernetes_namespace.security.metadata.0.name}.svc
  - ${var.fullname_override}-agent-injector-svc.${data.kubernetes_namespace.security.metadata.0.name}.svc.cluster.local
  issuerRef:
    name: ${var.vault_injector_cert_issuer_name}
YAML
}

# Create client certs
resource "kubernetes_manifest" "vault-client-certs" {
  depends_on = [data.kubernetes_namespace.security]
  yaml_body  = <<YAML
apiVersion: cert-manager.io/v1
kind: Certificate
metadata:
  name: ${var.vault_client_cert_name}
  namespace: ${data.kubernetes_namespace.security.metadata.0.name}
spec:
  commonName: ${var.fullname_override}.${data.kubernetes_namespace.security.metadata.0.name}.svc
  secretName: ${var.vault_client_cert_secret_name}
  secretTemplate:
    annotations:
      kubed.appscode.com/sync: "${data.terraform_remote_state.kube-management.outputs.vault_cert_namespace_label_key}=${data.terraform_remote_state.kube-management.outputs.vault_cert_namespace_label_value}" # Sync certificate to matching namespace
  subject:
    organizations:
    - Translucent Computing Inc
    organizationalUnits:
    - TEKStack
  duration: ${var.vault_client_cert_duration}
  renewBefore: ${var.vault_client_cert_renew_before}
  dnsNames:
  - ${var.fullname_override}.${data.kubernetes_namespace.security.metadata.0.name}.svc.cluster.local
  - ${var.fullname_override}-active.${data.kubernetes_namespace.security.metadata.0.name}.svc.cluster.local
  issuerRef:
    name: ${var.vault_cert_issuer_name}
YAML
}
