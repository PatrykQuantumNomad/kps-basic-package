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

# Create ConfigMaps for Grafana dashboards
resource "kubernetes_config_map" "dashboards" {
  count   = var.enable_metrics ? 1 : 0
  for_each = local.dashboards

  metadata {
    namespace = local.namespace
    name      = "${each.key}-dashboards"
    labels = {
      (local.grafana_dashboard_label_key != null ? local.grafana_dashboard_label_key : "") = (local.grafana_dashboard_label_value != null ? local.grafana_dashboard_label_value : "")
    }
  }

  data = {
    "${each.key}.json" = file("${path.module}/dashboard/${each.value}")
  }
}
