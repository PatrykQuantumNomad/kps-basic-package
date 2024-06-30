# TERRAGRUNT CONFIGURATION
#
# Configuration for the prod environment.
#
# Copyright 2024 Translucent Computing Inc.


# Include configurations that are common used across multiple environments.
include "root" {
  path = find_in_parent_folders()
}

# Include the infra
terraform {
  source = "${get_terragrunt_dir()}/../../../infra/deploy"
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

  # Prom stack TF state config
  data_prom_stack_bucket          = "tc-tekstack-kps-terraform-state-bucket"
  data_prom_stack_bucket_prefix = "gke/observability/prometheus-stack/${local.environment}"

  chart_version_crd = "1.8.0"
  chart_release_name_crd = "linkerd-crds"
  chart_version_control_plane = "1.16.11"
  chart_release_name_control_plane = "linkerd-cp"

  proxy_resources = {
    cpu = {
      limit =  "80m"
      request = "10m"
    }
    memory = {
      limit = "128Mi"
      request = "20Mi"
    }
    ephemeral-storage = {
      limit = ""
      request = ""
    }
  }

  proxy_init_resources = {
    cpu = {
      limit =  "100m"
      request = "20m"
    }
    memory = {
      limit = "20Mi"
      request = "20Mi"
    }
    ephemeral-storage = {
      limit = ""
      request = ""
    }
  }

  policy_controller_resources = {
    cpu = {
      limit =  "100m"
      request = "20m"
    }
    memory = {
      limit = "250Mi"
      request = "50Mi"
    }
    ephemeral-storage = {
      limit = ""
      request = ""
    }
  }

  destination_resources = {
    cpu = {
      limit =  "100m"
      request = "20m"
    }
    memory = {
      limit = "250Mi"
      request = "50Mi"
    }
    ephemeral-storage = {
      limit = ""
      request = ""
    }
  }

  sp_validator_resources = {
    cpu = {
      limit =  "100m"
      request = "20m"
    }
    memory = {
      limit = "250Mi"
      request = "50Mi"
    }
    ephemeral-storage = {
      limit = ""
      request = ""
    }
  }

  heartbeat_resources = {
    cpu = {
      limit =  "100m"
      request = "20m"
    }
    memory = {
      limit = "250Mi"
      request = "50Mi"
    }
    ephemeral-storage = {
      limit = ""
      request = ""
    }
  }

  identity_resources = {
    cpu = {
      limit =  "100m"
      request = "20m"
    }
    memory = {
      limit = "250Mi"
      request = "50Mi"
    }
    ephemeral-storage = {
      limit = ""
      request = ""
    }
  }

  proxy_injector_resources ={
    cpu = {
      limit =  "100m"
      request = "20m"
    }
    memory = {
      limit = "250Mi"
      request = "50Mi"
    }
    ephemeral-storage = {
      limit = ""
      request = ""
    }
  }

  cp_replicas = 2

  cert_subject = {
    "organizations" = [
      "Translucent Computing Inc"
    ]
    "organizationalUnits": [
      "TEKStack",
      "Kubert"
    ]
  }

  enable_metrics = false  # Default to false, change to true after observability tools are deployed
}
