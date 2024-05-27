/**
 * Main resources for external secrets deployment.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {
  namespace = data.terraform_remote_state.gke_man.outputs.kubert_security_namespace

  issuer_name = "external-secrets-issuer"

  webhook_cert_config = {
    "webhook": {
      "certManager": {
        "cert": {
          "create": true
          "issuerRef": {
            "group": "cert-manager.io"
            "kind": "Issuer"
            "name": local.issuer_name
          }
          "duration": var.cert_duration
          "renewBefore": var.cert_renew
        }
      }
    }
  }

  affinity = {
    "affinity": {
      "podAntiAffinity": {
        "requiredDuringSchedulingIgnoredDuringExecution": [
          {
            "labelSelector": {
              "matchLabels": {
                "app.kubernetes.io/name": var.chart_release_name
                "app.kubernetes.io/instance": var.chart_release_name
              }
            }
            "topologyKey": "kubernetes.io/hostname"
          }
        ]
      }
    }
  }

  affinity_webhook = {
    "webhook": {
      "affinity": {
        "podAntiAffinity": {
          "requiredDuringSchedulingIgnoredDuringExecution": [
            {
              "labelSelector": {
                "matchLabels": {
                  "app.kubernetes.io/name": "${var.chart_release_name}-webhook"
                  "app.kubernetes.io/instance": var.chart_release_name
                }
              }
              "topologyKey": "kubernetes.io/hostname"
            }
          ]
        }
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
            "app.kubernetes.io/name": var.chart_release_name
            "app.kubernetes.io/instance": var.chart_release_name
          }
        }
      }
    ]
  }

  topologySpreadConstraints_webook = {
    "webhook": {
      "topologySpreadConstraints": [
        {
          "maxSkew": 1
          "topologyKey": "topology.kubernetes.io/zone"
          "whenUnsatisfiable": "DoNotSchedule"
          "labelSelector": {
            "matchLabels": {
              "app.kubernetes.io/name": "${var.chart_release_name}-webhook"
              "app.kubernetes.io/instance": var.chart_release_name
            }
          }
        }
      ]
    }
  }
}

# Create selfsigned issuer
resource "kubernetes_manifest" "selfsigned_issuer" {
  manifest = {
    "apiVersion" = "cert-manager.io/v1"
    "kind" = "Issuer"
    "metadata" = {
      "name" = "external-secret-self-signed"
      "namespace" = local.namespace
    }
    "spec" = {
      "selfSigned" = {}
    }
  }
}

# Create certificate authoritiy
resource "kubernetes_manifest" "external_secret_ca_certs" {
  manifest = {
    "apiVersion" = "cert-manager.io/v1"
    "kind" = "Certificate"
    "metadata" = {
      "name" = "selfsigned-external-secret-ca"
      "namespace" = local.namespace
    }
    "spec" = {
      "isCA" = true
      "commonName" = "External Secret CA"
      "secretName" = "external-secret-ca-tls"
      "subject" = var.cert_subject
      "duration" = "87660h0m0s" # 10 years
      "privateKey" = {
        "algorithm" = "ECDSA"
        "size" = 256
      }
      "issuerRef" = {
        "group" = "cert-manager.io"
        "kind" = "Issuer"
        "name" = "external-secret-self-signed"
      }
    }
  }
}

# Create Cert Issuer
resource "kubernetes_manifest" "cert_issuer" {
  manifest = {
    "apiVersion" = "cert-manager.io/v1"
    "kind" = "Issuer"
    "metadata" = {
      "name" = local.issuer_name
      "namespace" = local.namespace
    }
    "spec" = {
      "ca" = {
        "secretName" = "external-secret-ca-tls"
      }
    }
  }
}

# Deploy external secrets chart
resource "helm_release" "external_secrets" {
  repository       = "https://charts.external-secrets.io"
  chart            = "external-secrets"

  name             = var.chart_release_name
  version          = var.chart_version
  namespace        = local.namespace

  values = [
    "${file("values.yaml")}",
    yamlencode(local.affinity),
    yamlencode(local.topologySpreadConstraints),
    yamlencode({resources=var.resources}),
    yamlencode(local.webhook_cert_config),
    yamlencode({webhook={resources=var.webhook_resources}}),
    yamlencode(local.affinity_webhook),
    yamlencode(local.topologySpreadConstraints_webook),
  ]

  set {
    name = "replicaCount"
    value =  var.replica_count
  }

  set {
    name = "webhook.replicaCount"
    value =  var.replica_count_webhook
  }

  set {
    name = "serviceMonitor.additionalLabels.${data.terraform_remote_state.prom_stack.outputs.prometheus_selector_key}"
    value = data.terraform_remote_state.prom_stack.outputs.prometheus_selector_value
  }
}

# Deploy CRDs for ES
module "kubectl" {
  depends_on             = [ helm_release.external_secrets ]
  source                 = "../../../../../../modules/kubectl_wrapper"
  cluster_name           = data.google_container_cluster.cluster.name
  cluster_ca_certificate = data.google_container_cluster.cluster.master_auth[0].cluster_ca_certificate
  kube_host              = "https://${data.google_container_cluster.cluster.private_cluster_config[0].private_endpoint}"
  always-apply           = true
  command                = "kubectl apply -n ${local.namespace} -f crds.yaml"
}

resource "kubernetes_config_map" "dashboards" {
  metadata {
    namespace = local.namespace
    name = "external-secrets-dashboards"
    labels = {
      "${data.terraform_remote_state.prom_stack.outputs.grafana_dashboard_label_key}" = "${data.terraform_remote_state.prom_stack.outputs.grafana_dashboard_label_value}"
    }
  }
  data = {
    "external-secrets.json" = file("${path.module}/dashboard/main.json")
  }
}

# Create Prometheus rule alerts
resource "kubernetes_manifest" "prometheus_external_secrets_alert_rules" {
  depends_on = [helm_release.external_secrets]
  manifest = {
    "apiVersion" = "monitoring.coreos.com/v1"
    "kind" = "PrometheusRule"
    "metadata" = {
      "labels" = {
        "${data.terraform_remote_state.prom_stack.outputs.prometheus_selector_key}" = "${data.terraform_remote_state.prom_stack.outputs.prometheus_selector_value}"
      }
      "name" = "external-secrets-rules"
      "namespace" = local.namespace
    }
    "spec" = {
      "groups" = [
          {
            "name" = "external-secrets"
            "rules" = [
              {
                "alert" = "ESOWebhookStatus"
                "expr" = <<-EOF
                  (sum(increase(controller_runtime_webhook_requests_total{service=~"external-secrets.*",code="500"}[1m]))
                  /
                  sum(increase(controller_runtime_webhook_requests_total{service=~"external-secrets.*"}[1m]))) > 10
                EOF
                "for" = "10m"
                "labels" = {
                  "severity" = "${data.terraform_remote_state.prom_stack.outputs.alert_severity_warning}"
                },
                "annotations" = {
                  "summary" = "ESO webhook request error percentage {{ $value }}%"
                  "description" = "The webhook HTTP status code indicates that a HTTP Request was answered successfully or not. If the Webhook pod is not able to serve the requests properly then that failure may cascade down to the controller or any other user of kube-apiserver."
                },
              },{
                "alert" = "ESOWebhookWorkqueue"
                "annotations" = {
                  "description" = "If the workqueue depth is > 0 for a longer period of time then this is an indicator for the controller not being able to reconcile resources in time. I.e. delivery of secret updates is delayed."
                  "summary" = "The {{ $labels.name }}` ESO controller workqueue depth. Depth {{ $value }}"
                }
                "expr" = <<-EOF
                  sum(
                    workqueue_depth{service=~"external-secrets.*"}
                  ) by (name) > 0
                EOF
                "for" = "0"
                "labels" = {
                  "severity" = "${data.terraform_remote_state.prom_stack.outputs.alert_severity_warning}"
                }
              },{
                "alert" = "ESOControllerReconcileLatency"
                "annotations" = {
                  "description" = "The controller should be able to reconcile resources within a reasonable time frame. When latency is high secret delivery may impacted."
                  "summary" = "ESO controllers {{ $labels.controller }}, p99: {{ $value }}"
                }
                "expr" = <<-EOF
                  histogram_quantile(0.99,
                    sum(rate(controller_runtime_reconcile_time_seconds_bucket{service=~"external-secrets.*"}[5m])) by (le, controller)
                  ) > 2
                EOF
                "for" = "0"
                "labels" = {
                  "severity" = "${data.terraform_remote_state.prom_stack.outputs.alert_severity_warning}"
                }
              }, {
                "alert" = "ESOControllerReconcileError"
                "expr" = <<-EOF
                  (sum(increase(
                    controller_runtime_reconcile_total{service=~"external-secrets.*",result="error"}[1m])
                  ) by (controller)) > 5
                EOF
                "for" = "10m"
                "labels" = {
                  "severity" = "${data.terraform_remote_state.prom_stack.outputs.alert_severity_critical}"
                }
                "annotations" = {
                  "summary" = "ESO controller {{ $labels.controller }} reconcile errors: {{ $value}} ."
                  "description" = "The controller should be able to reconcile resources without errors. When errors occur secret delivery may be impacted which could cascade down to the secret consuming applications"
                }
              }
          ]
        }
      ]
    }
  }
}
