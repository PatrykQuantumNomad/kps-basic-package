/**
 * Main resources for Linkerd.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {
  namespace = data.terraform_remote_state.gke_man.outputs.kubert_security_namespace
}

# Deploy linkerd crds chart
resource "helm_release" "linkerd_crds" {
  repository       = "https://helm.linkerd.io/stable"
  chart            = "linkerd-crds"

  name             = var.chart_release_name_crd
  version          = var.chart_version_crd
  namespace        = local.namespace

  # Installed with GKE deployment
  set {
    name = "enableHttpRoutes"
    value = false
  }
}

# Retrieve issuer tls ca
data "kubernetes_secret" "issuer_tls" {
  metadata {
    name = "linkerd-identity-issuer"
    namespace = local.namespace
  }
}

# Deploy linkerd control plane chart
resource "helm_release" "linkerd_control_plane" {
  depends_on       =  [ helm_release.linkerd_crds,
                        data.kubernetes_secret.issuer_tls
                      ]
  repository       = "https://helm.linkerd.io/stable"
  chart            = "linkerd-control-plane"

  name             = var.chart_release_name_control_plane
  version          = var.chart_version_control_plane
  namespace        = local.namespace
  timeout          = 600

  # helm values
  values = [
    "${file("values.yaml")}",
    yamlencode({proxy={resources=var.proxy_resources}}),
    yamlencode({proxyInit={resources=var.proxy_init_resources}}),
    yamlencode({policyController={resources=var.policy_controller_resources}}),
    yamlencode({proxyInjectorResources=var.proxy_injector_resources}),
    yamlencode({destinationResources=var.destination_resources}),
    yamlencode({spValidatorResources=var.sp_validator_resources}),
    yamlencode({heartbeatResources=var.heartbeat_resources}),
    yamlencode({identityResources=var.identity_resources})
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
    name  = "proxyInjector.injectCaFrom"
    value = "${local.namespace}/selfsigned-linkerd-ca"
  }
  set {
    name  = "profileValidator.injectCaFrom"
    value = "${local.namespace}/selfsigned-linkerd-ca"
  }
  set {
    name  = "policyValidator.injectCaFrom"
    value = "${local.namespace}/selfsigned-linkerd-ca"
  }

  # Metrics
  set {
    name = "podMonitor.labels.${data.terraform_remote_state.prom_stack.outputs.prometheus_selector_key}"
    value = data.terraform_remote_state.prom_stack.outputs.prometheus_selector_value
  }
  set {
    name = "prometheusUrl"
    value = data.terraform_remote_state.prom_stack.outputs.prometheus_url
  }
}

resource "kubernetes_config_map" "dashboards" {
  metadata {
    namespace = local.namespace
    name = "linkerd-deployment-dashboards"
    labels = {
      "${data.terraform_remote_state.prom_stack.outputs.grafana_dashboard_label_key}" = "${data.terraform_remote_state.prom_stack.outputs.grafana_dashboard_label_value}"
    }
  }
  data = {
    "linkerd-deployment.json" = file("${path.module}/dashboard/deployment.json")
  }
}
resource "kubernetes_config_map" "dashboards_authority" {
  metadata {
    namespace = local.namespace
    name = "linkerd-authority-dashboards"
    labels = {
      "${data.terraform_remote_state.prom_stack.outputs.grafana_dashboard_label_key}" = "${data.terraform_remote_state.prom_stack.outputs.grafana_dashboard_label_value}"
    }
  }
  data = {
    "linkerd-authority.json" = file("${path.module}/dashboard/authority.json")
  }
}
resource "kubernetes_config_map" "dashboards_cronjob" {
  metadata {
    namespace = local.namespace
    name = "linkerd-cronjob-dashboards"
    labels = {
      "${data.terraform_remote_state.prom_stack.outputs.grafana_dashboard_label_key}" = "${data.terraform_remote_state.prom_stack.outputs.grafana_dashboard_label_value}"
    }
  }
  data = {
    "linkerd-cronjob.json" = file("${path.module}/dashboard/cronjob.json")
  }
}
resource "kubernetes_config_map" "dashboards_daemonset" {
  metadata {
    namespace = local.namespace
    name = "linkerd-daemonset-dashboards"
    labels = {
      "${data.terraform_remote_state.prom_stack.outputs.grafana_dashboard_label_key}" = "${data.terraform_remote_state.prom_stack.outputs.grafana_dashboard_label_value}"
    }
  }
  data = {
    "linkerd-daemonset.json" = file("${path.module}/dashboard/daemonset.json")
  }
}
