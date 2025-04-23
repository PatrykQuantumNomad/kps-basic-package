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
  source = "${get_terragrunt_dir()}/../../../infra/config"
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
  environment = element(split("/",path_relative_to_include()), 0)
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

  # TF state for GKE management after Vault deployment
  data_gke_man_after_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_gke_man_after_bucket_prefix = "gke/management/${local.environment}/after_security"

  # Vault TF state config
  data_vault_bucket          = "tc-tekstack-kps-terraform-state-bucket"
  data_vault_bucket_prefix   = "gke/security/vault/${local.environment}"

  # SSO PostgreSQL TF state config
  data_postgresql_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_postgresql_bucket_prefix = "gke/security/postgresql/${local.environment}"

  # Vault bootstrap config TF state config
  data_vault_bootstrap_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_vault_bootstrap_bucket_prefix = "gke/security/vault/${local.environment}/bootstrap"

  # Langflow PostgreSQL TF state config
  data_postgresql_langflow_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_postgresql_langflow_bucket_prefix = "gke/langflow/postgresql/${local.environment}"

  # Kube Auth
  kube_vault_auth_role_name = "pods"
  kube_auth_token_ttl = 7200 # Set it to 2h

  # KV
  kv_2_path = "kv-v2"

  ## Common cert attributes
  cert_ou           = "Kubert"
  cert_organization = "Translucent Computing Inc"
  cert_country      = "CA"
  cert_locality     = "Toronto"
  cert_province     = "Ontario"

  ## root Cert
  pki_key_type        = "ec"
  pki_key_bits        = 256
  pki_ttl_seconds     = 58752000 # 60*60*24*680 680 days
  pki_max_ttl_seconds = 62208000 # 60*60*24*720 720 days

  ## Intermediate certificate
  pki_intermediate_cert_signed_ttl_seconds = 58752000 # 60*60*24*680 680 days

  ## database intermediate Cert
  pki_database_key_type        = "ec"
  pki_database_key_bits        = "256"
  pki_database_ttl_seconds     = 7776000 # 60*60*24*30 90 days
  pki_database_max_ttl_seconds = 13824000 # 60*60*24*160 160 days

  # Database config
  database_path = "database"

  ## SSO Database Certs
  pki_database_sso_cert_role    = "kubert-database-sso-cert-backend-role"
  pki_database_sso_service_name = "postgresql-sso"
  database_sso_role_name = "database-sso-role"
  database_sso_keycloak_static_role = "database-sso-keycloak-static-role"
  database_sso_metrics_static_role  = "database-sso-metrics-static-role"
  database_sso_role_default_ttl = 172800 # 60*60*48 2 days
  database_sso_role_max_ttl     = 604800 # 60*60*24*7 7 days
  database_sso_static_role_rotation_period = 86400 # 60*60*24 every 24h

  ## Langflow Database
  pki_database_langflow_cert_role    = "kubert-database-langflow-cert-backend-role"
  pki_database_langflow_service_name = "postgresql-langflow"
  database_langflow_role_name = "database-langflow-role"
  database_langflow_ide_static_role = "database-langflow-ide-static-role"
  database_langflow_metrics_static_role  = "database-langflow-metrics-static-role"
  database_langflow_role_default_ttl = 345600 # 60*60*24*5 5 days
  database_langflow_role_max_ttl     = 604800 # 60*60*24*7 7 days
  database_langflow_static_role_rotation_period = 172800 # 60*60*48 every 48h

  # Password Policy for Vault
  password_policy = "kps-password-policy"

  # Job Image
  kube_job_image = "northamerica-northeast2-docker.pkg.dev/tcinc-dev/tc-tekstack-kps-na-ne2-docker-images/kube-job:51eaa4d"

  # Slack
  slack_api_info="https://hooks.slack.com/services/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"
  slack_api_warning="https://hooks.slack.com/services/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"
  slack_api_critical="https://hooks.slack.com/services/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"

  kv_slack_api_info     = "api/slack/info"
  kv_slack_api_warning  = "api/slack/warning"
  kv_slack_api_critical = "api/slack/critical"

  lobechat_openai_api_key = "sk-lobchat-sa-ZTFFCjnFeUowj9gB9mZQT3BlbkFJY5iSllsDGVWFlIPiBIW7"
  lobechat_anthropic_api_key = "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"
  kv_lobechat_openai_api_key = "api/openai/lobechat"
  kv_lobechat_anthropic_api_key = "api/anthropic/lobechat"
  kv_lobechat_access_key = "lobechat-access-key"

  google_oauth_client_path = "client/google"
  google_oauth_client_id = "1058729452937-bnn602otkjd47aom1ej5otc5r7pqg5go.apps.googleusercontent.com"
  google_oauth_client_secret = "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"

  configure_sso_database = true # Default to false, change to true once the SSO database is deployed
  configure_langflow_database = true # Default to false, change to true once the Langflow database is deployed
}
