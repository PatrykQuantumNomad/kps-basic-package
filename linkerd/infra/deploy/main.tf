/**
 * Main resources for Linkerd.
 *
 * This Terraform script is used to deploy Linkerd resources, including
 * ConfigMaps for Grafana dashboards, and Helm charts for Linkerd CRDs and
 * control plane. It also retrieves necessary secrets and configures resource
 * limits for Linkerd components.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {
  // Namespace to be used for the Linkerd resources, fetched from remote state
  namespace = data.terraform_remote_state.gke_man.outputs.kubert_security_namespace

  // Mapping of dashboard names to their corresponding JSON files
  dashboards = {
    "linkerd-deployment"  = "deployment.json"
    "linkerd-authority"   = "authority.json"
    "linkerd-cronjob"     = "cronjob.json"
    "linkerd-daemonset"   = "daemonset.json"
    "linkerd-health"      = "health.json"
    "linkerd-job"         = "job.json"
    "linkerd-namespace"   = "namespace.json"
    "linkerd-pod"         = "pod.json"
    "linkerd-replicaset"  = "replicaset.json"
    "linkerd-route"       = "route.json"
    "linkerd-service"     = "service.json"
    "linkerd-statefulset" = "statefulset.json"
    "linkerd-top"         = "top.json"
  }
}

# Deploy Linkerd CRDs using Helm
resource "helm_release" "linkerd_crds" {
  repository       = "https://helm.linkerd.io/stable"
  chart            = "linkerd-crds"

  name             = var.chart_release_name_crd
  version          = var.chart_version_crd
  namespace        = local.namespace

  # Set custom values for the Helm chart
  set {
    name = "enableHttpRoutes"
    value = false
  }
}

# Retrieve issuer TLS CA from Kubernetes secret
data "kubernetes_secret" "issuer_tls" {
  metadata {
    name = "linkerd-identity-issuer"
    namespace = local.namespace
  }
}

# Deploy Linkerd control plane using Helm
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

  # Provide custom values files and inline YAML for resource limits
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

  # Set the number of replicas for the control plane components
  set {
    name  = "controllerReplicas"
    value = var.cp_replicas
  }

  # Set sensitive values from Kubernetes secrets
  set_sensitive {
    name  = "identityTrustAnchorsPEM"
    value = "${data.kubernetes_secret.issuer_tls.data["ca.crt"]}"
  }

  # Set CA injection for various components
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

  # Set Prometheus configuration for metrics
  set {
    name = "podMonitor.labels.${data.terraform_remote_state.prom_stack.outputs.prometheus_selector_key}"
    value = data.terraform_remote_state.prom_stack.outputs.prometheus_selector_value
  }
  set {
    name = "prometheusUrl"
    value = data.terraform_remote_state.prom_stack.outputs.prometheus_url
  }
}

# Create ConfigMaps for Grafana dashboards
resource "kubernetes_config_map" "dashboards" {
  for_each = local.dashboards

  metadata {
    namespace = local.namespace
    name      = "${each.key}-dashboards"
    labels = {
      (data.terraform_remote_state.prom_stack.outputs.grafana_dashboard_label_key) = data.terraform_remote_state.prom_stack.outputs.grafana_dashboard_label_value
    }
  }

  data = {
    "${each.key}.json" = file("${path.module}/dashboard/${each.value}")
  }
}
