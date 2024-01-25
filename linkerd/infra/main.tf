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
                        data.kubernetes_secret.issuer_tls,
                        kubernetes_manifest.proxy_cert,
                        kubernetes_manifest.policy_cert,
                        kubernetes_manifest.profile_cert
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


}
