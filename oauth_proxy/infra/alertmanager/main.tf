/**
 * Main resources for Oauth Proxy deployment.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {
  # where to deploy the proxy
  namespace = data.terraform_remote_state.gke_man.outputs.kubert_observability_namespace

  # KC client credentials for alertmanager
  am_client_id = data.terraform_remote_state.kc_man.outputs.client_am_client_id
  am_client_role = data.terraform_remote_state.kc_man.outputs.client_am_role_admin

  alert_manager_ingress_host = data.terraform_remote_state.kube-prometheus-stack.outputs.alertmanager_ingress_hostname
  cors_allow_alermanager_urls = "https://${local.alert_manager_ingress_host}, ${data.terraform_remote_state.keycloak.outputs.keycloak_url}"
  oidc_url = "${data.terraform_remote_state.keycloak.outputs.keycloak_url}/auth/realms/${data.terraform_remote_state.keycloak-management.outputs.keycloak_ops_realm}"


  alert_manager_config = <<EOF
config:
  cookieName: ${var.cookie_name}
  existingSecret: ${var.alertmanager_secret_name}
  configFile: |-
      email_domains = [ "${data.terraform_remote_state.keycloak-management.outputs.trusted_domain}" ]
      upstreams = [ "static://202" ]
  EOF

  alertmanager_pod_annotations = <<EOF
ingress:
  path: /${var.oauth2_url_prefix}
  pathType: Prefix
  hosts:
    - ${local.alert_manager_ingress_host}
  tls:
    - secretName: alerts-tls
      hosts:
        - ${local.alert_manager_ingress_host}
  annotations:
    kubernetes.io/ingress.class: "nginx"
    external-dns.alpha.kubernetes.io/hostname: ${local.alert_manager_ingress_host}.
    cert-manager.io/cluster-issuer: ${data.terraform_remote_state.cert-manager.outputs.cluster_issuer_letsencrypt_name}
    nginx.ingress.kubernetes.io/force-ssl-redirect: "true"
    nginx.ingress.kubernetes.io/proxy-body-size: "1024m"
    nginx.ingress.kubernetes.io/enable-cors: "true"
    nginx.ingress.kubernetes.io/cors-allow-methods: "*"
    nginx.ingress.kubernetes.io/cors-allow-origin: "${local.cors_allow_alermanager_urls}"
    nginx.ingress.kubernetes.io/cors-allow-credentials: "true"
    nginx.ingress.kubernetes.io/limit-rps: "5"
    nginx.ingress.kubernetes.io/configuration-snippet: |
        more_clear_headers "Server";
        more_clear_headers "X-Powered-By";
        more_set_headers "X-Frame-Options SAMEORIGIN";
        more_set_headers "X-Xss-Protection: 1; mode=block";
        more_set_headers "X-Content-Type-Options: nosniff";
        more_set_headers "X-Permitted-Cross-Domain-Policies: none";
        more_set_headers "Referrer-Policy: no-referrer";
EOF

  alertmanager_oauth_proxy_resources = {
    resources = var.alertmanager_oauth_proxy_resources
  }

  extra_args = {
    extraArgs = {
      proxy-prefix = "${var.oauth2_url_prefix}"
    }
  }
}

# Deploy keycloak chart
resource "helm_release" "oauth_proxy" {
  repository       = "https://oauth2-proxy.github.io/manifests"
  chart            = "oauth2-proxy"

  name             = var.chart_release_name
  version          = var.chart_version
  namespace        = local.namespace

  values = [
    "${file("values.yaml")}",
    yamlencode(local.alertmanager_oauth_proxy_resources),
    local.alert_manager_config,
    local.alertmanager_pod_annotations
  ]

  # Set full name
  set {
    name  = "fullnameOverride"
    value = var.alertmanager_fullname_override
  }

  # Set Redirect url
  set {
    name  = "extraArgs.redirect-url"
    value = "https://${local.alert_manager_ingress_host}/${var.oauth2_url_prefix}/callback"
  }
  # Set oidc url
  set {
    name  = "extraArgs.oidc-issuer-url"
    value = local.oidc_url
  }
  # Allowed role
  set {
    name  = "extraArgs.allowed-role"
    value = "${local.am_client_id}:${local.am_client_role}"
  }
}
