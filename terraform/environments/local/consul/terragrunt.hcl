# TERRAGRUNT CONFIGURATION
#
# Configuration for the prod environment.
#
# Copyright 2023 Translucent Computing Inc.


# Include configurations that are common used across multiple environments.
include "root" {
  path = find_in_parent_folders()
}

# Include the module
terraform {
  source = "../../../modules//consul"
}

# Generate providers
generate "provider" {
  path = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents = <<EOF
provider "helm" {
  kubernetes {
    config_path = "~/.kube/config"
  }
}
EOF
}


# Inputs for modules
inputs = {

  release_name = "consul-local"
  repository_url = "https://helm.releases.hashicorp.com"
  chart_name = "consul"
  namespace = "default"
  values_path = "${get_path_to_repo_root()}/terraform/environments/local/consul/values.yaml"
}
