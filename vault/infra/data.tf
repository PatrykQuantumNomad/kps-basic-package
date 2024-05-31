/**
 * Data resources for Vault deployment.
 *
 * Copyright 2023 Translucent Computing Inc.
 */


# Retrieve access token
data "google_service_account_access_token" "default" {
  target_service_account = var.impersonate_account
  scopes                 = ["cloud-platform"]
  lifetime               = "660s"
}

data "google_container_cluster" "cluster" {
  project  = var.project_id
  name     = var.cluster_name
  location = var.cluster_location
}

# Retrieve GKE Management from TF state
data "terraform_remote_state" "gke_man" {
  backend = "gcs"
  config = {
    bucket = var.data_gke_man_bucket
    prefix = var.data_gke_man_bucket_prefix
  }
}

# Retrieve KMS from TF state
data "terraform_remote_state" "kms" {
  backend = "gcs"
  config = {
    bucket = var.data_kms_bucket
    prefix = var.data_kms_bucket_prefix
  }
}

# Retrieve Ingress from TF state
data "terraform_remote_state" "ingress" {
  backend = "gcs"
  config = {
    bucket = var.data_ingress_bucket
    prefix = var.data_ingress_bucket_prefix
  }
}

# Retrieve Ingress from TF state
data "terraform_remote_state" "certs" {
  backend = "gcs"
  config = {
    bucket = var.data_certs_bucket
    prefix = var.data_certs_bucket_prefix
  }
}

# Retrieve VPC from TF state
data "terraform_remote_state" "vpc" {
  backend = "gcs"
  config = {
    bucket = var.data_vpc_bucket
    prefix = var.data_vpc_bucket_prefix
  }
}

# Retrieve Atlantis from TF state
data "terraform_remote_state" "atlantis" {
  backend = "gcs"
  config = {
    bucket = var.data_atlantis_bucket
    prefix = var.data_atlantis_bucket_prefix
  }
}

# Retrieve Atlantis from TF state
data "terraform_remote_state" "es_man" {
  backend = "gcs"
  config = {
    bucket = var.data_external_secret_management_bucket
    prefix = var.data_external_secret_management_bucket_prefix
  }
}

# Retrieve Prom stack from TF state
data "terraform_remote_state" "prom_stack" {
  backend = "gcs"
  config = {
    bucket = var.data_prom_stack_bucket
    prefix = var.data_prom_stack_bucket_prefix
  }
}
