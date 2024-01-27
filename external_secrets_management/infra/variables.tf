/**
 * Variables for external secrets configuration.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

variable "impersonate_account" {
  type        = string
  description = "The service account that TF used for Google provider."
}

variable "environment" {
  description = "The deployment environment."
  type        = string
}

variable "project_id" {
  description = "Project ID."
  type        = string
}

variable "cluster_name" {
  description = "Cluster name."
  type        = string
}

variable "cluster_location" {
  description = "Cluster zone or region."
  type        = string
}

variable "data_gke_man_bucket" {
  description = "TF state GCS bucket for GKE management"
  type        = string
}

variable "data_gke_man_bucket_prefix" {
  description = "Folder for the GCS bucket for GKE management"
  type        = string
}

variable "data_vault_bucket" {
  description = "TF state GCS bucket for Vault deployment."
  type        = string
}

variable "data_vault_bucket_prefix" {
  description = "Folder for the GCS bucket for Vault deployment."
  type        = string
}

variable "data_vault_config_bucket" {
  description = "TF state GCS bucket for Vault configuration."
  type        = string
}

variable "data_vault_config_bucket_prefix" {
  description = "Folder for the GCS bucket for Vault configuration."
  type        = string
}

variable "vault_database_sso_tls_secret_name" {
  description = "Name of the secret where the Vault certificated is stored."
  type        = string
}

variable "vault_databs_sso_tls_ttl" {
  description = "The time after which this certificate will no longer be valid."
  type        = string
}

variable "database_sso_service_name" {
  description = "The name of the PostgreSQL database service. Which is used for cert common name."
  type        = string
}
