/**
 * Main resources for replicator deployment.
 *
 * Copyright 2023 Translucent Computing Inc.
 */


# Deploy replicator chart
resource "helm_release" "replicator" {
  repository       = "https://helm.mittwald.de/"
  chart            = "kubernetes-replicator"

  name             = var.chart_release_name
  version          = var.chart_version
  namespace        = data.terraform_remote_state.gke_man.outputs.kubert_security_namespace

  # helm values
  set {
    name = "resources"
    value = jsonencode(var.resources)
  }

  set_list {
    name = "args"
    value = [
      "-resync-period=30m",
      "-allow-all=false",
      "-log-format=json"
    ]
  }
}
