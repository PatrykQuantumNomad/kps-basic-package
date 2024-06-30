/*

This Terraform configuration file is responsible for setting up the monitoring and alerting.
It conditionally includes resources to enable metrics and create necessary Kubernetes ConfigMaps
and Prometheus rules based on the 'enable_metrics' variable. The configuration retrieves remote
state outputs from the Prometheus stack to integrate dashboards and alert rules for cert-manager.

Usage:
- Set the variable 'enable_metrics' to 'true' to enable metrics and deploy the monitoring resources.
- When 'enable_metrics' is 'false', the monitoring resources will not be deployed.

Variables:
- enable_metrics: A boolean variable to control whether metrics and monitoring
  resources should be deployed.

Dependencies:
- Requires a Prometheus and Grafana stack deployed and configured to use the outputs for
  dashboard labels and alert rules.
*/

locals {
  grafana_dashboard_label_key = try(data.terraform_remote_state.prom_stack[0].outputs.grafana_dashboard_label_key, null)
  grafana_dashboard_label_value = try(data.terraform_remote_state.prom_stack[0].outputs.grafana_dashboard_label_value, null)
  prometheus_selector_key = try(data.terraform_remote_state.prom_stack[0].outputs.prometheus_selector_key, null)
  prometheus_selector_value = try(data.terraform_remote_state.prom_stack[0].outputs.prometheus_selector_value, null)
  alert_severity_critical = try(data.terraform_remote_state.prom_stack[0].outputs.alert_severity_critical, null)
  alert_severity_info = try(data.terraform_remote_state.prom_stack[0].outputs.alert_severity_info, null)
  alert_severity_warning = try(data.terraform_remote_state.prom_stack[0].outputs.alert_severity_warning, null)

  rules = <<EOF
metrics:
  prometheusRule:
    groups:
      - name: Keycloak
        rules:
          - alert: KeycloakInstanceNotAvailable
            annotations:
              message: "Keycloak instance in namespace {{ `{{` }} $labels.namespace {{ `}}` }} has not been available for the last 5 minutes."
            expr: |
              absent(kube_pod_status_ready{namespace="${local.namespace}", condition="true"} * on (pod) kube_pod_labels{pod=~"{{ include "common.names.fullname" . }}-\\d+", namespace="${local.namespace}"}) != 0
            for: 5m
            labels:
              severity: ${(local.alert_severity_critical != null ? local.alert_severity_critical : "")}
          - alert: KeycloakJavaHeapThresholdExceeded
            annotations:
              message: >-
                {{ `{{` }} printf "%0.0f" $value {{ `}}` }}% heap usage of {{ `{{` }} $labels.area {{ `}}` }} in pod {{ `{{` }}
                $labels.pod {{ `}}` }}, namespace {{ `{{` }} $labels.namespace {{ `}}` }}.
            expr: |
              100 * jvm_memory_bytes_used{area="heap",namespace="${local.namespace}"}
                / jvm_memory_bytes_max{area="heap",namespace="${local.namespace}"}
                > 90
            for: 1m
            labels:
              severity: ${(local.alert_severity_warning != null ? local.alert_severity_warning : "")}
          - alert: KeycloakJavaNonHeapThresholdExceeded
            annotations:
              message: >-
                {{ `{{` }} printf "%0.0f" $value {{ `}}` }}% nonheap usage of {{ `{{` }} $labels.area {{ `}}` }} in pod {{ `{{` }}
                $labels.pod {{ `}}` }}, namespace {{ `{{` }} $labels.namespace {{ `}}` }}.
            expr: |
              100 * jvm_memory_bytes_used{area="nonheap",namespace="${local.namespace}"}
                / jvm_memory_bytes_max{area="nonheap",namespace="${local.namespace}"}
                > 90
            for: 1m
            labels:
              severity: ${(local.alert_severity_warning != null ? local.alert_severity_warning : "")}
          - alert: KeycloakJavaGCTimePerMinuteScavenge
            annotations:
              message: >-
                Amount of time per minute spent on garbage collection of {{ `{{` }} $labels.area {{ `}}` }}
                in pod {{ `{{` }} $labels.pod {{ `}}` }}, namespace {{ `{{` }} $labels.namespace {{ `}}` }} exceeds 90%.
                This could indicate that the available heap memory is insufficient.
            expr: |
              increase(jvm_gc_collection_seconds_sum{gc="PS Scavenge",namespace="${local.namespace}"}[1m]) > 1 * 60 * 0.9
            for: 1m
            labels:
              severity: ${(local.alert_severity_warning != null ? local.alert_severity_warning : "")}
          - alert: KeycloakJavaGCTimePerMinuteMarkSweep
            annotations:
              message: >-
                Amount of time per minute spent on garbage collection of {{ `{{` }} $labels.area {{ `}}` }}
                in pod {{ `{{` }} $labels.pod {{ `}}` }}, namespace {{ `{{` }} $labels.namespace {{ `}}` }} exceeds 90%.
                This could indicate that the available heap memory is insufficient.
            expr: |
              increase(jvm_gc_collection_seconds_sum{gc="PS MarkSweep",namespace="${local.namespace}"}[1m]) > 1 * 60 * 0.9
            for: 1m
            labels:
              severity: ${(local.alert_severity_warning != null ? local.alert_severity_warning : "")}
          - alert: KeycloakJavaDeadlockedThreads
            annotations:
              message: >-
                Number of threads in deadlock state of {{ `{{` }} $labels.area {{ `}}` }}
                in pod {{ `{{` }} $labels.pod {{ `}}` }}, namespace {{ `{{` }} $labels.namespace {{ `}}` }}
            expr: |
              jvm_threads_deadlocked{namespace="${local.namespace}"}
                > 0
            for: 1m
            labels:
              severity: ${(local.alert_severity_warning != null ? local.alert_severity_warning : "")}
          - alert: KeycloakLoginFailedThresholdExceeded
            annotations:
              message: >-
                More than 50 failed login attempts for realm {{ `{{` }} $labels.realm {{ `}}` }},
                provider {{ `{{` }} $labels.provider {{ `}}` }}, namespace {{ `{{` }} $labels.namespace {{ `}}` }}
                over the last 5 minutes. (Rate of {{ `{{` }} printf "%0f" $value {{ `}}` }})
            expr: >
              rate(keycloak_failed_login_attempts{namespace="${local.namespace}"}[5m])
              * 300 > 50
            for: 5m
            labels:
              severity: ${(local.alert_severity_warning != null ? local.alert_severity_warning : "")}
          - alert: KeycloakAPIRequestDuration90PercThresholdExceeded
            annotations:
              message: >-
                90% of the total requests are not served within 1 second for the last 5 minutes for the RH SSO API in the {{ `{{` }} $labels.namespace {{ `}}` }} namespace
            expr: >
              (sum(rate(keycloak_request_duration_bucket{le="1000.0"}[5m])) by (job)
              /
              sum(rate(keycloak_request_duration_count[5m])) by (job)) < 0.90
            for: 5m
            labels:
              severity: ${(local.alert_severity_warning != null ? local.alert_severity_warning : "")}
          - alert: KeycloakAPIRequestDuration99PercThresholdExceeded
            annotations:
              message: >-
                99.5% of the total requests are not served within 10 seconds for the last 5 minutes for the RH SSO API in the {{ `{{` }} $labels.namespace {{ `}}` }} namespace
            expr: >
              (sum(rate(keycloak_request_duration_bucket{le="10000.0"}[5m])) by (job)
              /
              sum(rate(keycloak_request_duration_count[5m])) by (job)) < 0.995
            for: 5m
            labels:
              severity: ${(local.alert_severity_warning != null ? local.alert_severity_warning : "")}
EOF
}


# Retrieve Prom stack from TF state
data "terraform_remote_state" "prom_stack" {
  count   = var.enable_metrics ? 1 : 0
  backend = "gcs"
  config = {
    bucket = var.data_prom_stack_bucket
    prefix = var.data_prom_stack_bucket_prefix
  }
}

resource "kubernetes_config_map" "dashboards" {
  count   = var.enable_metrics ? 1 : 0
  metadata {
    namespace = local.namespace
    name = "keycloak-dashboards"
    labels = {
      (local.grafana_dashboard_label_key != null ? local.grafana_dashboard_label_key : "") = (local.grafana_dashboard_label_value != null ? local.grafana_dashboard_label_value : "")
    }
  }
  data = {
    "keycloak.json" = file("${path.module}/dashboard/main.json")
  }
}
