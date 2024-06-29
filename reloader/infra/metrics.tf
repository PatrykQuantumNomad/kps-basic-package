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

# Retrieve Prom stack from TF state
data "terraform_remote_state" "prom_stack" {
  count   = var.enable_metrics ? 1 : 0
  backend = "gcs"
  config = {
    bucket = var.data_prom_stack_bucket
    prefix = var.data_prom_stack_bucket_prefix
  }
}
