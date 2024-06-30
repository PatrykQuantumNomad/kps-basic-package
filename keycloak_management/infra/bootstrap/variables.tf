/**
 * Variables for Keycloak bootstrap.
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

variable "region" {
  description = "Project default region."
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

# TF data sources

variable "data_gke_man_bucket" {
  description = "TF state GCS bucket for GKE management."
  type        = string
}

variable "data_gke_man_bucket_prefix" {
  description = "Folder for the GCS bucket for GKE management."
  type        = string
}

variable "data_gke_man_after_bucket" {
  description = "TF state GCS bucket for GKE management after Vault deployment."
  type        = string
}

variable "data_gke_man_after_bucket_prefix" {
  description = "Folder for the GCS bucket for GKE management after Vault deployment."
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

variable "data_keycloak_bucket" {
  description = "TF state GCS bucket for Keycloak deployment."
  type        = string
}

variable "data_keycloak_bucket_prefix" {
  description = "Folder for the GCS bucket for Keycloak deployment."
  type        = string
}

variable "kube_job_image" {
  description = "Docker image to use to execute Kube job."
  type        = string
}

variable "terraform_client_id" {
  description = "Keycloak Terraform client Id"
  type        = string
}

variable "keycloak_client_terraform_path" {
  description = "Vault KV path for Keycloak Terraform client secret."
  type        = string
}
