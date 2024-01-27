/**
 * Main resources for reloader deployment.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {
  namespace = data.terraform_remote_state.gke_man.outputs.kubert_security_namespace
}

# Deploy reloader chart
resource "helm_release" "reloader" {
  repository       = "https://stakater.github.io/stakater-charts"
  chart            = "reloader"

  name             = var.chart_release_name
  version          = var.chart_version
  namespace        = local.namespace

  values = [
    "${file("values.yaml")}",
    yamlencode({resources=var.resources}),
  ]
}
