/**
 * Main resources for Linkerd.
 *
 * Copyright 2024 Translucent Computing Inc.
 */


# Deploy replicator chart
resource "helm_release" "replicator" {
  repository       = "https://helm.linkerd.io/stable"
  chart            = "linkerd"

  name             = var.chart_release_name
  version          = var.chart_version
  namespace        = data.terraform_remote_state.gke_man.outputs.kubert_security_namespace

  # helm values
  values = [
    yamlencode({resources=var.resources})
  ]

}
