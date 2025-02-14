# TERRAGRUNT CONFIGURATION
#
# Configuration for the prod environment.
#
# Copyright 2023 Translucent Computing Inc.


# Include configurations that are common used across multiple environments.
include "root" {
  path = find_in_parent_folders()
}

# Include the infra
terraform {
  source = "${get_terragrunt_dir()}/../../infra"
}

locals {
  # Automatically load environment-level variables
  environment_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))

  # Unpack variables for easy access
  project_id       = local.environment_vars.locals.project_id
  region           = local.environment_vars.locals.region
  short_region     = local.environment_vars.locals.short_region
  zone1            = local.environment_vars.locals.zone1
  service_account  = local.environment_vars.locals.service_account

  # This will get the directory name
  environment = basename(path_relative_to_include())
}

# Inputs for infra
inputs = {
  environment         = local.environment
  project_id          = local.project_id
  region              = local.region
  short_region        = local.short_region
  impersonate_account = local.service_account
  cluster_name        = "tc-tekstack-kps-${local.environment}-cluster"
  cluster_location    = local.zone1

  # TF state for GKE management
  data_gke_man_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_gke_man_bucket_prefix = "gke/management/${local.environment}/initial"

  # VPC TF state config
  data_vpc_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_vpc_bucket_prefix = "vpc/${local.environment}"

  # KMS TF state config
  data_kms_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_kms_bucket_prefix = "kms/${local.environment}"

  # Ingress TF state config
  data_ingress_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_ingress_bucket_prefix = "gke/ingress/nginx_ingress/${local.environment}"

  # Certs TF state config
  data_certs_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_certs_bucket_prefix = "gke/ingress/cert-manager/certs/${local.environment}"

  # VPC TF state config
  data_vpc_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_vpc_bucket_prefix = "vpc/${local.environment}"

  # Atlantis TF state config
  data_atlantis_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_atlantis_bucket_prefix = "atlantis/prod"

  # Prom stack TF state config
  data_prom_stack_bucket          = "tc-tekstack-kps-terraform-state-bucket"
  data_prom_stack_bucket_prefix = "gke/observability/prometheus-stack/${local.environment}"


  # External secret management TF state config
  data_external_secret_management_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_external_secret_management_bucket_prefix = "gke/security/external_secrets/management/${local.environment}"

  chart_version      = "0.27.0"
  chart_release_name = "vault"
  fullname_override  = "vault"

  vault_service_account_name   =  "tc-tekstack-kps-${local.environment}-vault-sa"
  vault_root_token_secret_name =  "tc-tekstack-kps-${local.environment}-vault-token-sm"

  server_resources = {
    requests = {
      cpu    = "200m"
      memory = "256Mi"
    }
    limits = {
      cpu    = "200m"
      memory = "256Mi"
    }
  }

  injector_resources = {
    requests = {
      cpu    = "35m"
      memory = "64Mi"
    }
    limits = {
      cpu    = "100m"
      memory = "128Mi"
    }
  }

  vault_data_mount_path = "/vault/data"

  # Certs

  cert_subject = {
    "organizations" = [
      "Translucent Computing Inc"
    ]
    "organizationalUnits": [
      "TEKStack",
      "Kubert"
    ]
  }

  # Vault Cert config
  vault_server_cert_name         = "vault-server-certificate"
  vault_server_cert_secret_name  = "vault-server-tls"
  vault_server_cert_duration     = "2160h0m0s" # 90 days
  vault_server_cert_renew_before = "2040h0m0s" # 85 days

  # Vault injector cert config
  vault_injector_cert_name         = "vault-injector-certificate"
  vault_injector_cert_secret_name  = "vault-injector-tls"
  vault_injector_cert_duration     = "2160h0m0s" # 90 days
  vault_injector_cert_renew_before = "2040h0m0s" # 85 days

  # Vault client cert config
  vault_client_cert_name         = "vault-client-certificate"
  vault_client_cert_secret_name  = "vault-client-tls"
  vault_client_cert_duration     = "2160h0m0s" # 90 days
  vault_client_cert_renew_before = "2040h0m0s" # 85 days

  vault_cert_namespace_label_selector = {
    key   = "kubert-vault-certs"
    value = "true"
  }

  vault_injector_namespace_label_selector = {
    key   = "kubert-valut-injector"
    value = "true"
  }

  database_sso_volume_mount_path = "/vault/database_sso"
  database_langflow_volume_mount_path = "/vault/database_langflow"

  prometheus_retention_time = "24h"

  configure_sso_database = true # Default to false, change to true once the SSO database is deployed
  enable_metrics = true  # Default to false, change to true after observability tools are deployed
  configure_langflow_database = true # Default to false, change to true once the Langflow database is deployed
}
