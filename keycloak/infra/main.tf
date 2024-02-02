/**
 * Main resources for Keycloak deployment.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {
  namespace = data.terraform_remote_state.gke_man.outputs.kubert_sso_namespace
}

# Deploy keycloak chart
resource "helm_release" "keycloak" {
  repository       = "https://charts.external-secrets.io"
  chart            = "keycloak"

  name             = var.chart_release_name
  version          = var.chart_version
  namespace        = local.namespace

  values = [
    "${file("values.yaml")}",
    yamlencode({resources=var.resources}),
  ]
}
