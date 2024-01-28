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
    "${file("values.yaml")}",
    yamlencode({primary={resources=var.primary_resources}})
  ]

  set {
    name = "fullnameOverride"
    value = data.terraform_remote_state.vault_config.outputs.pki_database_sso_service_name
  }

  set {
    name = "primary.storageClass"
    value = data.terraform_remote_state.gke_man.outputs.storageclass_standard_retain_wait
  }
  set {
    name = "primary.size"
    value = var.primary_storage_size
  }

}
