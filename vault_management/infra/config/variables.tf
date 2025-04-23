/**
 * Variables for Vault config.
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

variable "data_postgresql_bucket" {
  description = "TF state GCS bucket for PostgreSQL deployment."
  type        = string
}

variable "data_postgresql_bucket_prefix" {
  description = "Folder for the GCS bucket for PostgreSQL deployment."
  type        = string
}

variable "data_vault_bootstrap_bucket" {
  description = "TF state GCS bucket for Vault bootstrap config."
  type        = string
}

variable "data_vault_bootstrap_bucket_prefix" {
  description = "Folder for the GCS bucket for Vault bootstrap config."
  type        = string
}

variable "data_postgresql_langflow_bucket" {
  description = "TF state GCS bucket for Langflow PostgreSQL deployment."
  type        = string
}

variable "data_postgresql_langflow_bucket_prefix" {
  description = "Folder for the GCS bucket for Langflow PostgreSQL deployment."
  type        = string
}

# Auth

variable "kube_vault_auth_role_name" {
  type        = string
  description = "Generic Vault kubernetes auth role name"
}

variable "kube_auth_token_ttl" {
  type        = number
  description = "Time to live for Kube auth token in seconds."
}

variable "kv_2_path" {
  type        = string
  description = "Key/Value 2 path"
}

# Common cert variables

variable "cert_ou" {
  type        = string
  description = "Specifies the OU (OrganizationalUnit) values in the subject field of the resulting certificate."
}
variable "cert_organization" {
  type        = string
  description = "Specifies the O (Organization) values in the subject field of the resulting certificate."
}
variable "cert_country" {
  type        = string
  description = "Specifies the C (Country) values in the subject field of the resulting certificate."
}
variable "cert_locality" {
  type        = string
  description = "Specifies the L (Locality) values in the subject field of the resulting certificate."
}
variable "cert_province" {
  type        = string
  description = "Specifies the ST (Province) values in the subject field of the resulting certificate."
}

# PKI

# certs
variable "pki_key_type" {
  type        = string
  description = "Specifies the desired key type; must be rsa, ed25519 or ec."
}

variable "pki_key_bits" {
  type        = string
  description = "Specifies the number of bits to use. This must be changed to a valid value if the key_type is ec, e.g., 224, 256, 384 or 521."
}

variable "pki_ttl_seconds" {
  type        = number
  description = "Root PKI time to live in seconds."
}

variable "pki_max_ttl_seconds" {
  type        = number
  description = "Root PKI max time to live in seconds."
}

variable "pki_database_ttl_seconds" {
  type        = number
  description = "Databases intermediate PKI time to live in seconds."
}

variable "pki_database_max_ttl_seconds" {
  type        = number
  description = "Databases intermediate PKI max time to live in seconds."
}

variable "pki_database_key_type" {
  type        = string
  description = "Specifies the desired key type; must be rsa, ed25519 or ec."
}

variable "pki_database_key_bits" {
  type        = string
  description = "Specifies the number of bits to use. This must be changed to a valid value if the key_type is ec, e.g., 224, 256, 384 or 521."
}

variable "pki_database_sso_cert_role" {
  description = "SSO databases backend role name for PKI intermediate cert."
  type        = string
}

variable "pki_database_sso_service_name" {
  description = "SSO database service name used for cert allow domain."
  type        = string
}

variable "pki_database_langflow_cert_role" {
  description = "Langflow databases backend role name for PKI intermediate cert."
  type        = string
}

variable "pki_database_langflow_service_name" {
  description = "Langflow database service name used for cert allow domain."
  type        = string
}

variable "pki_intermediate_cert_signed_ttl_seconds" {
  description = "TTL for the signed intermediate certificate"
  type        = number
}

# Database Config

variable "database_path" {
  description = "Vault database mount path."
  type        = string
}

variable "database_sso_role_name" {
  description = "Vault SSO database role name."
  type        = string
}

variable "database_sso_keycloak_static_role" {
  description = "Name of the Keycloak static role"
  type        = string
}

variable "database_sso_metrics_static_role" {
  description = "Name of the Metrics static role"
  type        = string
}

variable "database_sso_role_default_ttl" {
  type        = number
  description = "PostgreSQL dynamic role time to live."
}

variable "database_sso_role_max_ttl" {
  type        = number
  description = "PostgreSQL dynamic role max time to live."
}

variable "database_sso_static_role_rotation_period" {
  type        = number
  description = "PostgreSQL keycloak static role rotation period."
}

variable "database_langflow_role_name" {
  description = "Vault Langflow database role name."
  type        = string
}

variable "database_langflow_ide_static_role" {
  description = "Name of the Langflow IDE static role"
  type        = string
}

variable "database_langflow_metrics_static_role" {
  description = "Name of the Metrics static role for Langflow Database."
  type        = string
}

variable "database_langflow_role_default_ttl" {
  type        = number
  description = "LangFlow PostgreSQL dynamic role time to live."
}

variable "database_langflow_role_max_ttl" {
  type        = number
  description = "LangFlow PostgreSQL dynamic role max time to live."
}

variable "database_langflow_static_role_rotation_period" {
  type        = number
  description = "LangFlow PostgreSQL keycloak static role rotation period."
}

variable "password_policy" {
  description = "Vault password policy."
  type        = string
}

variable "kube_job_image" {
  description = "Docker image to use to execute Kube job."
  type        = string
}

variable "slack_api_info" {
  description = "Slack Webhook URL for INFO messages."
  type        = string
}
variable "slack_api_warning" {
  description = "Slack Webhook URL for WARNING messages."
  type        = string
}
variable "slack_api_critical" {
  description = "Slack Webhook URL for CRITICAL messages."
  type        = string
}

variable "kv_slack_api_info" {
  description = "KV path for Slack INFO webhook"
  type        = string
}
variable "kv_slack_api_warning" {
  description = "KV path for Slack WARNING webhook"
  type        = string
}
variable "kv_slack_api_critical" {
  description = "KV path for Slack CRITICAL webhook"
  type        = string
}

variable "lobechat_openai_api_key" {
  description = "OpenAI API Key for Lobe chat"
  type        = string
}

variable "lobechat_anthropic_api_key" {
  description = "Anthropic API Key for Lobe chat"
  type        = string
}

variable "kv_lobechat_openai_api_key" {
  description = "KV path for OpenAI Lobe chat API Key"
  type        = string
}

variable "kv_lobechat_anthropic_api_key" {
  description = "KV path for Anthropic Lobe chat API Key"
  type        = string
}

variable "kv_lobechat_access_key" {
  description = "KV path for Lobe chat access key"
  type        = string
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

variable "google_oauth_client_id" {
  description = "Google Oauth client id"
  type        = string
}
variable "google_oauth_client_secret" {
  description = "Google Oauth client secret"
  type        = string
}
variable "google_oauth_client_path" {
  description = "Google Oauth KV path"
  type        = string
}

variable "pki_recreation_id" {
  description = "Change this value to force recreation of PKI certificates"
  type        = string
  default     = "recreation-2025-04-23"  # Update this value when you want to recreate certificates
}
