/**
 * Main resources for replicator deployment.
 *
 * Copyright 2023 Translucent Computing Inc.
 */


# Deploy replicator chart
resource "helm_release" "replicator" {
  repository       = "https://helm.mittwald.de/mittwald"
  chart            = "kubernetes-replicator"

  name             = var.chart_release_name
  version          = var.chart_version
  namespace        = data.terraform_remote_state.gke_man.outputs.kubert_security_namespace

  # helm values
  set {
    name = "resources"
    value = yamlencode(var.resources)
  }

  set {
    name = "args"
    value = yamlencode([
      "-resync-period=30m",
      "-allow-all=false",
      "-log-format=json"
    ])
  }
}
