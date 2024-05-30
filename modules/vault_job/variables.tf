/**
 * Variable for Vault Job module
 *
 * Copyright 2024 Translucent Computing Inc.
 */

variable "name_prefix" {
  description = "Prefix for resource names to ensure uniqueness."
  type        = string
}

variable "namespace" {
  description = "The namespace to deploy the ConfigMap and Job."
  type        = string
}

variable "vault_kubernetes_auth_role" {
  description = "The Vault Kubernetes auth role name used by Vault Agent."
  type        = string
}

variable "vault_tls_secret_name" {
  description = "The Vault TLS Kubernetes secret name to be used by Vault Agent."
  type        = string
}

variable "kube_job_image" {
  description = "Docker image to use to execute Kube job."
  type        = string
}

variable "job_args_additional" {
  description = "The additional args that will be added to the job script name args."
  type        = list(string)
  default     = []
}

variable "script_args" {
  description = "Additional script arguments."
  type        = map(string)
}

variable "script_path" {
  description = "Local path to the script template that will be saved in the config map as a bash script."
  type        = string
}

variable "vault_url" {
  description = "The Vault URL to the Vault service deployed in Kubernetes."
  type        = string
}

variable "use_linkerd_await" {
  description = "Whether to use linkerd-await utility to gracefully shutdown the Linkerd proxy."
  type        = bool
  default     = false
}

variable "vault_inject_secrets" {
  description = "List of Vault secrets to inject"
  type        = map(string)
  default     = {}
}

variable "vault_inject_templates" {
  description = "List of Vault inject templates"
  type        = map(string)
  default     = {}
}

variable "additional_annotations" {
  description = "Additional annotations to be merged with the default ones"
  type        = map(string)
  default     = {}
}

variable "init_containers" {
  description = "List of init containers to run before the main Job container."
  type        = list(object({
      name          = string
      image         = string
      command       = list(string)
      args          = list(string)
      volume_mounts = list(object({
        name      = string
        mountPath = string
      }))
    }))
  default     = []
}
