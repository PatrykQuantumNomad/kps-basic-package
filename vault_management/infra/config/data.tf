/**
 * Data for Vault config.
 *
 * Copyright 2024 Translucent Computing Inc.
 */


# Retrieve access token
data "google_service_account_access_token" "default" {
  target_service_account = var.impersonate_account
  scopes                 = ["cloud-platform"]
  lifetime               = "660s"
}

# Query for the GKE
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

# Retrieve GKE Management deployed after Vault from TF state
data "terraform_remote_state" "gke_man_after" {
  backend = "gcs"
  config = {
    bucket = var.data_gke_man_after_bucket
    prefix = var.data_gke_man_after_bucket_prefix
  }
}

# Retrieve Vault from TF state
data "terraform_remote_state" "vault" {
  backend = "gcs"
  config = {
    bucket = var.data_vault_bucket
    prefix = var.data_vault_bucket_prefix
  }
}

# Retrieve SSO PostgreSQL from TF state
data "terraform_remote_state" "postgresql" {
  count   = var.configure_sso_database ? 1 : 0
  backend = "gcs"
  config = {
    bucket = var.data_postgresql_bucket
    prefix = var.data_postgresql_bucket_prefix
  }
}

# Retrieve Vault bootstrap from TF state
data "terraform_remote_state" "vault_bootstrap" {
  backend = "gcs"
  config = {
    bucket = var.data_vault_bootstrap_bucket
    prefix = var.data_vault_bootstrap_bucket_prefix
  }
}


# Retrieve Langflow PostgreSQL from TF state
data "terraform_remote_state" "postgresql_langflow" {
  count   = var.configure_langflow_database ? 1 : 0
  backend = "gcs"
  config = {
    bucket = var.data_postgresql_langflow_bucket
    prefix = var.data_postgresql_langflow_bucket_prefix
  }
}
