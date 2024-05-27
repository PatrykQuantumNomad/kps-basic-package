/**
 * Prom rules for Keycloak deployment.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {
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
              absent(kube_pod_status_ready{namespace="{{ include "common.names.namespace" . }}", condition="true"} * on (pod) kube_pod_labels{pod=~"{{ include "common.names.fullname" . }}-\\d+", namespace="{{ include "common.names.namespace" . }}"}) != 0
            for: 5m
            labels:
              severity: ${data.terraform_remote_state.prom_stack.outputs.alert_severity_critical}
          - alert: KeycloakJavaHeapThresholdExceeded
            annotations:
              message: >-
                {{ `{{` }} printf "%0.0f" $value {{ `}}` }}% heap usage of {{ `{{` }} $labels.area {{ `}}` }} in pod {{ `{{` }}
                $labels.pod {{ `}}` }}, namespace {{ `{{` }} $labels.namespace {{ `}}` }}.
            expr: |
              100 * jvm_memory_bytes_used{area="heap",namespace="{{ include "common.names.namespace" . }}"}
                / jvm_memory_bytes_max{area="heap",namespace="{{ include "common.names.namespace" . }}"}
                > 90
            for: 1m
            labels:
              severity: ${data.terraform_remote_state.prom_stack.outputs.alert_severity_warning}
          - alert: KeycloakJavaNonHeapThresholdExceeded
            annotations:
              message: >-
                {{ `{{` }} printf "%0.0f" $value {{ `}}` }}% nonheap usage of {{ `{{` }} $labels.area {{ `}}` }} in pod {{ `{{` }}
                $labels.pod {{ `}}` }}, namespace {{ `{{` }} $labels.namespace {{ `}}` }}.
            expr: |
              100 * jvm_memory_bytes_used{area="nonheap",namespace="{{ include "common.names.namespace" . }}"}
                / jvm_memory_bytes_max{area="nonheap",namespace="{{ include "common.names.namespace" . }}"}
                > 90
            for: 1m
            labels:
              severity: ${data.terraform_remote_state.prom_stack.outputs.alert_severity_warning}
          - alert: KeycloakJavaGCTimePerMinuteScavenge
            annotations:
              message: >-
                Amount of time per minute spent on garbage collection of {{ `{{` }} $labels.area {{ `}}` }}
                in pod {{ `{{` }} $labels.pod {{ `}}` }}, namespace {{ `{{` }} $labels.namespace {{ `}}` }} exceeds 90%.
                This could indicate that the available heap memory is insufficient.
            expr: |
              increase(jvm_gc_collection_seconds_sum{gc="PS Scavenge",namespace="{{ include "common.names.namespace" . }}"}[1m]) > 1 * 60 * 0.9
            for: 1m
            labels:
              severity: ${data.terraform_remote_state.prom_stack.outputs.alert_severity_warning}
          - alert: KeycloakJavaGCTimePerMinuteMarkSweep
            annotations:
              message: >-
                Amount of time per minute spent on garbage collection of {{ `{{` }} $labels.area {{ `}}` }}
                in pod {{ `{{` }} $labels.pod {{ `}}` }}, namespace {{ `{{` }} $labels.namespace {{ `}}` }} exceeds 90%.
                This could indicate that the available heap memory is insufficient.
            expr: |
              increase(jvm_gc_collection_seconds_sum{gc="PS MarkSweep",namespace="{{ include "common.names.namespace" . }}"}[1m]) > 1 * 60 * 0.9
            for: 1m
            labels:
              severity: ${data.terraform_remote_state.prom_stack.outputs.alert_severity_warning}
          - alert: KeycloakJavaDeadlockedThreads
            annotations:
              message: >-
                Number of threads in deadlock state of {{ `{{` }} $labels.area {{ `}}` }}
                in pod {{ `{{` }} $labels.pod {{ `}}` }}, namespace {{ `{{` }} $labels.namespace {{ `}}` }}
            expr: |
              jvm_threads_deadlocked{namespace="{{ include "common.names.namespace" . }}"}
                > 0
            for: 1m
            labels:
              severity: ${data.terraform_remote_state.prom_stack.outputs.alert_severity_warning}
          - alert: KeycloakLoginFailedThresholdExceeded
            annotations:
              message: >-
                More than 50 failed login attempts for realm {{ `{{` }} $labels.realm {{ `}}` }},
                provider {{ `{{` }} $labels.provider {{ `}}` }}, namespace {{ `{{` }} $labels.namespace {{ `}}` }}
                over the last 5 minutes. (Rate of {{ `{{` }} printf "%0f" $value {{ `}}` }})
            expr: >
              rate(keycloak_failed_login_attempts{namespace="{{ include "common.names.namespace" . }}"}[5m])
              * 300 > 50
            for: 5m
            labels:
              severity: ${data.terraform_remote_state.prom_stack.outputs.alert_severity_warning}
          - alert: KeycloakInstanceNotAvailable
            annotations:
              message: >-
                Keycloak instance in namespace {{ `{{` }} $labels.namespace {{ `}}` }} has not
                been available for the last 5 minutes.
            expr: >
              (1 - absent(kube_pod_status_ready{namespace="{{ include "common.names.namespace" . }}", condition="true"}
              * on (pod) group_left (label_deploymentConfig)
              kube_pod_labels{label_deploymentConfig="sso"})) == 0
            for: 5m
            labels:
              severity: ${data.terraform_remote_state.prom_stack.outputs.alert_severity_warning}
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
              severity: ${data.terraform_remote_state.prom_stack.outputs.alert_severity_warning}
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
              severity: ${data.terraform_remote_state.prom_stack.outputs.alert_severity_warning}
          - alert: KeycloakDatabaseNotAvailable
            annotations:
              message: >-
                RH SSO database in namespace {{ `{{` }} $labels.namespace {{ `}}` }} is not
                available for the last 5 minutes.
            expr: >
              (1 - absent(kube_pod_status_ready{namespace="{{ include "common.names.namespace" . }}", condition="true"}
              * on (pod) group_left (label_deploymentConfig)
              kube_pod_labels{label_deploymentConfig="sso-postgresql"})) == 0
            for: 5m
            labels:
              severity: ${data.terraform_remote_state.prom_stack.outputs.alert_severity_warning}
EOF
}
