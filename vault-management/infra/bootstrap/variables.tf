/**
 * Variables for Nginx Ingress Controller.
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

variable "data_gke_man_bucket" {
  description = "TF state GCS bucket for GKE management."
  type        = string
}

variable "data_gke_man_bucket_prefix" {
  description = "Folder for the GCS bucket for GKE management."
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

variable "kube_job_image" {
  description = "Docker image to use to execute Kube job."
  type        = string
}

variable "terraform_user" {
  description = "Vault terraform user."
  type        = string
}

variable "password_policy" {
  description = "Vault password policy."
  type        = string
}

variable "admin_policy" {
  description = "Admin policy used with Terraform user"
  type        = string
}

variable "terraform_user_secret_name" {
  description = "Terraform user secret name for Google Secret Manager."
  type        = string
}

variable "terraform_password_secret_name" {
  description = "Terraform user password secret name for Google Secret Manager."
  type        = string
}
