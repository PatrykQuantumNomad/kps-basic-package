/**
 * Variables for replicator deployment.
 *
 * Copyright 2023 Translucent Computing Inc.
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
