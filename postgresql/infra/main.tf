/**
 * Main resources for postgresql deployment.
 *
 * Copyright 2023 Translucent Computing Inc.
 */


# Deploy replicator chart
resource "helm_release" "replicator" {
  repository       = "oci://registry-1.docker.io/bitnamicharts"
  chart            = "postgresql"

  name             = var.chart_release_name
  version          = var.chart_version
  namespace        = data.terraform_remote_state.gke_man.outputs.kubert_security_namespace

  # helm values
  values = [
    yamlencode({resources=var.resources})
  ]

}
