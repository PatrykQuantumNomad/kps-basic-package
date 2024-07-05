/**
 * Variables for Linkerd.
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

variable "data_prom_stack_bucket" {
  description = "TF state GCS bucket for Prom Stack deployment."
  type        = string
}

variable "data_prom_stack_bucket_prefix" {
  description = "Folder for the GCS bucket for Prom Stack deployment."
  type        = string
}


variable "chart_version_crd" {
  description = "Helm chart version to deploy CRDs."
  type        = string
}

variable "chart_release_name_crd" {
  type        = string
  description = "Helm chart release name CRDs"
}

variable "chart_version_control_plane" {
  description = "Helm chart version to deploy control plane."
  type        = string
}

variable "chart_release_name_control_plane" {
  type        = string
  description = "Helm chart release name control plane."
}

variable "proxy_resources" {
  type = object({
    cpu = object({
      limit   = string
      request = string
    })
    memory = object({
      limit   = string
      request = string
    })
    ephemeral-storage = object({
      limit   = string
      request = string
    })
  })
  description = "Compute Resources required by the container. CPU/RAM/ephemeral-storage requests/limits"
}

variable "proxy_init_resources" {
  type = object({
    cpu = object({
      limit   = string
      request = string
    })
    memory = object({
      limit   = string
      request = string
    })
    ephemeral-storage = object({
      limit   = string
      request = string
    })
  })
  description = "Compute Resources required by the container. CPU/RAM/ephemeral-storage requests/limits"
}

variable "policy_controller_resources" {
  type = object({
    cpu = object({
      limit   = string
      request = string
    })
    memory = object({
      limit   = string
      request = string
    })
    ephemeral-storage = object({
      limit   = string
      request = string
    })
  })
  description = "Compute Resources required by the container. CPU/RAM/ephemeral-storage requests/limits"
}

variable "destination_resources" {
  type = object({
    cpu = object({
      limit   = string
      request = string
    })
    memory = object({
      limit   = string
      request = string
    })
    ephemeral-storage = object({
      limit   = string
      request = string
    })
  })
  description = "Compute Resources required by the container. CPU/RAM/ephemeral-storage requests/limits"
}

variable "sp_validator_resources" {
  type = object({
    cpu = object({
      limit   = string
      request = string
    })
    memory = object({
      limit   = string
      request = string
    })
    ephemeral-storage = object({
      limit   = string
      request = string
    })
  })
  description = "Compute Resources required by the container. CPU/RAM/ephemeral-storage requests/limits"
}

variable "heartbeat_resources" {
  type = object({
    cpu = object({
      limit   = string
      request = string
    })
    memory = object({
      limit   = string
      request = string
    })
    ephemeral-storage = object({
      limit   = string
      request = string
    })
  })
  description = "Compute Resources required by the container. CPU/RAM/ephemeral-storage requests/limits"
}

variable "identity_resources" {
  type = object({
    cpu = object({
      limit   = string
      request = string
    })
    memory = object({
      limit   = string
      request = string
    })
    ephemeral-storage = object({
      limit   = string
      request = string
    })
  })
  description = "Compute Resources required by the container. CPU/RAM/ephemeral-storage requests/limits"
}

variable "proxy_injector_resources" {
  type = object({
    cpu = object({
      limit   = string
      request = string
    })
    memory = object({
      limit   = string
      request = string
    })
    ephemeral-storage = object({
      limit   = string
      request = string
    })
  })
  description = "Compute Resources required by the container. CPU/RAM/ephemeral-storage requests/limits"
}

variable "cp_replicas" {
  description = "Replicas of the control plane pods."
  type        = number
}

variable "enable_metrics" {
  description = "Flag to metrics resource creation"
  type        = bool
  default     = false
}
