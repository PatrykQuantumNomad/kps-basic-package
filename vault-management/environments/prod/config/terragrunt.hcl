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
  data_gke_man_bucket_prefix = "gke/management/${local.environment}"

  # Vault TF state config
  data_vault_bucket          = "tc-tekstack-kps-terraform-state-bucket"
  data_vault_bucket_prefix = "gke/security/vault/${local.environment}"

  # Kube Auth
  kube_vault_auth_role_name = "pods"
  kube_auth_token_ttl = 7200 # Set it to 2h

  # KV
  kv_2_path = "kv-v2"

  # Common cert attributes
  cert_ou           = "Kubert"
  cert_organization = "Translucent Computing Inc"
  cert_country      = "CA"
  cert_locality     = "Toronto"
  cert_province     = "Ontario"


  # Linkerd Certs
  pki_linkerd_key_type            = "ec"
  pki_linkerd_key_bits            = 256
  pki_linkerd_private_key_format  = "der"

  ## Linkerd root Cert
  pki_linkerd_ttl_seconds     = 25920000 # 60*60*24*365 300 days
  pki_linkerd_max_ttl_seconds = 31536000 # 60*60*24*365 365 days
  pki_linkerd_root_cert_role  = "kubert-linkerd-root-cert-backend-role"

  ## Linkerd intermediate Cert
  pki_linkerd_int_ttl_seconds     = 2592000 # 60*60*24*30 30 days
  pki_linkerd_int_max_ttl_seconds = 5184000 # 60*60*24*60 60 days
  pki_linkerd_int_cert_role = "kubert-linkerd-int-cert-backent-role"
}
