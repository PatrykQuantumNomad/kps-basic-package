/**
 * Main resources for reloader deployment.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {
  namespace = data.terraform_remote_state.gke_man.outputs.kubert_security_namespace
  fullname = "reloader"

  affinity = {
    "affinity": {
      "podAntiAffinity": {
        "requiredDuringSchedulingIgnoredDuringExecution": [
          {
            "labelSelector": {
              "matchLabels": {
                "app": local.fullname
                "release": var.chart_release_name
              }
            }
            "topologyKey": "kubernetes.io/hostname"
          }
        ]
      }
    }
  }

  topologySpreadConstraints = {
    "topologySpreadConstraints": [
      {
        "maxSkew": 1
        "topologyKey": "topology.kubernetes.io/zone"
        "whenUnsatisfiable": "DoNotSchedule"
        "labelSelector": {
          "matchLabels": {
            "app": local.fullname
            "release": var.chart_release_name
          }
        }
      }
    ]
  }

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
    yamlencode({reloader={deployment={resources=var.resources}}}),
    yamlencode(local.affinity),
    yamlencode(local.topologySpreadConstraints),
  ]

  set {
    name = "fullnameOverride"
    value = local.fullname
  }

  # Metrics
  set {
    name = "reloader.podMonitor.labels.${data.terraform_remote_state.prom_stack.outputs.prometheus_selector_key}"
    value = data.terraform_remote_state.prom_stack.outputs.prometheus_selector_value
  }
}
