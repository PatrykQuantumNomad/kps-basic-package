/**
 * Main resources for Linkerd.
 *
 * Copyright 2024 Translucent Computing Inc.
 */


# Deploy linkerd crd chart
resource "helm_release" "linkerd_crd" {
  repository       = "https://helm.linkerd.io/stable"
  chart            = "linkerd-crd"

  name             = var.chart_release_name_crd
  version          = var.chart_version_crd
  namespace        = data.terraform_remote_state.gke_man.outputs.kubert_security_namespace
}

# Deploy linkerd control plane chart
resource "helm_release" "linkerd_control_plane" {
  repository       = "https://helm.linkerd.io/stable"
  chart            = "linkerd-control-plane"

  name             = var.chart_release_name_control_plane
  version          = var.chart_version_control_plane
  namespace        = data.terraform_remote_state.gke_man.outputs.kubert_security_namespace

  # helm values
  values = [
    yamlencode({proxy={resources=var.proxy_resources}}),
    yamlencode({policyController={resource=var.policy_controller_resources}}),
    yamlencode({proxyInit={resources=var.proxy_init_resources}})
  ]

  set {
    name = "controllerReplicas"
    value = var.cp_replicas
  }

}
