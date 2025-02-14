/**
 * Variables for Vault deployment.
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

# TF data source config

variable "data_gke_man_bucket" {
  description = "TF state GCS bucket for GKE management"
  type        = string
}

variable "data_gke_man_bucket_prefix" {
  description = "Folder for the GCS bucket for GKE management"
  type        = string
}

variable "data_kms_bucket" {
  description = "The GCS bucket where the KMS configuration is stored."
  type        = string
}

variable "data_kms_bucket_prefix" {
  description = "The GCS bucket prefix where the KMS configuration is stored."
  type        = string
}

variable "data_ingress_bucket" {
  description = "The GCS bucket where the Ingress configuration is stored."
  type        = string
}

variable "data_ingress_bucket_prefix" {
  description = "The GCS bucket prefix where the Ingress configuration is stored."
  type        = string
}

variable "data_certs_bucket" {
  description = "The GCS bucket where the Certs configuration is stored."
  type        = string
}

variable "data_certs_bucket_prefix" {
  description = "The GCS bucket prefix where the Certs configuration is stored."
  type        = string
}

variable "data_vpc_bucket" {
  description = "The GCS bucket where the VPC configuration is stored."
  type        = string
}

variable "data_vpc_bucket_prefix" {
  description = "The GCS bucket prefix where the VPC configuration is stored."
  type        = string
}

variable "data_atlantis_bucket" {
  description = "The GCS bucket where the Atlantis configuration is stored."
  type        = string
}

variable "data_atlantis_bucket_prefix" {
  description = "The GCS bucket prefix where the Atlantis configuration is stored."
  type        = string
}

variable "data_external_secret_management_bucket_prefix" {
  description = "The GCS bucket prefix where the External Secret management configuration is stored."
  type        = string
}

variable "data_external_secret_management_bucket" {
  description = "The GCS bucket where the External Secret management configuration is stored."
  type        = string
}

variable "data_prom_stack_bucket" {
  description = "TF state GCS bucket for Prom Stack deployment."
  type        = string
}

variable "data_prom_stack_bucket_prefix" {
  description = "Folder for the GCS bucket for Prom Stack deployment."
  type        = string
}

# Helm config

variable "chart_version" {
  description = "Helm chart version to deploy."
  type        = string
}

variable "chart_release_name" {
  type        = string
  description = "Helm chart release name"
}

variable "fullname_override" {
  type        = string
  description = "Name used to overrid the consul kube asset names."
}

# Create Cert - Variables
variable "cert_subject" {
  description = "Certificate subject"
  type = object({
    organizations = list(string)
    organizationalUnits = list(string)
  })
}

variable "vault_server_cert_name" {
  type        = string
  description = "Name of the Vault server cert."
}

variable "vault_server_cert_secret_name" {
  type        = string
  description = "Name of the Valut server cert secret name."
}

variable "vault_server_cert_duration" {
  type        = string
  description = "Vault server cert duration before it expires."
}

variable "vault_server_cert_renew_before" {
  type        = string
  description = "When to renew the Vault server cert before duration elapses."
}

variable "vault_injector_cert_name" {
  type        = string
  description = "Name of the Vault injector cert."
}

variable "vault_injector_cert_secret_name" {
  type        = string
  description = "Name of the Valut injector cert secret name."
}

variable "vault_injector_cert_duration" {
  type        = string
  description = "Vault injector cert duration before it expires."
}

variable "vault_injector_cert_renew_before" {
  type        = string
  description = "When to renew the Vault server cert before duration elapses."
}

variable "vault_client_cert_name" {
  type        = string
  description = "Name of the Vault client cert."
}

variable "vault_client_cert_secret_name" {
  type        = string
  description = "Name of the Valut client cert secret name."
}

variable "vault_client_cert_duration" {
  type        = string
  description = "Vault client cert duration before it expires."
}

variable "vault_client_cert_renew_before" {
  type        = string
  description = "When to renew the Vault client cert before duration elapses."
}

variable "vault_cert_namespace_label_selector" {
  type        = object({
    key   = string
    value = string
  })
  description = "Label key/value to used for Namespaces and Namespace selectors to allow replication of Vault certs."
}

variable "vault_injector_namespace_label_selector" {
  type        = object({
    key   = string
    value = string
  })
  description = "Label key/value to used for Namespaces and Namespace selectors to allow injection of Cert Manager cert."
}

variable "server_resources" {
  type = object({
    requests = object({
      cpu    = string
      memory = string
    })
    limits = object({
      cpu    = string
      memory = string
    })
  })
  description = "Compute Resources required by the container. CPU/RAM requests/limits"
}

variable "injector_resources" {
  type = object({
    requests = object({
      cpu    = string
      memory = string
    })
    limits = object({
      cpu    = string
      memory = string
    })
  })
  description = "Compute Resources required by the container. CPU/RAM requests/limits"
}

variable "vault_service_account_name" {
  description = "Name of the SA used to unseal Vault"
  type        = string
}

variable "vault_data_mount_path" {
  description = "Mounth path on Vault server to the data dir."
  type        = string
}

variable "vault_root_token_secret_name" {
  description = "Name of the secret in secert manager that stores the root token for Vault."
  type        = string
}

variable "database_sso_volume_mount_path" {
  description = "Volume mount path for database SSO secret."
  type        = string
}

variable "prometheus_retention_time" {
  description = "Specifies the amount of time that Prometheus metrics are retained in memory."
  type        = string
}

variable "enable_metrics" {
  description = "Flag to metrics resource creation"
  type        = bool
  default     = false
}

variable "configure_sso_database" {
  description = "Flag to control the SSO database configuration."
  type        = bool
  default     = false
}

variable "configure_langflow_database" {
  description = "Flag to control the Langflow database configuration."
  type        = bool
  default     = false
}

variable "database_langflow_volume_mount_path" {
  description = "Volume mount path for database Langflow secret."
  type        = string
}
