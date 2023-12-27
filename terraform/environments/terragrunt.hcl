# TERRAGRUNT CONFIGURATION
#
# Global configuration for all the environments
#
# Copyright 2023 Translucent Computing Inc.


locals {
  # Automatically load environment-level variables
  environment_vars = read_terragrunt_config("${get_terragrunt_dir()}/env.hcl")

  terraform_version        = local.environment_vars.locals.terraform_version
  helm_version             = local.environment_vars.locals.helm_version
}


# Generate Terraform and Provider versions
generate "versions" {
  path      = "versions.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
terraform {
  required_version = "${local.terraform_version}"

  required_providers {
    helm = {
      version = "${local.helm_version}"
    }
  }
}
EOF
}
