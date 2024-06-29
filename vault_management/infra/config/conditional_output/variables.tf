variable "pki_database_sso_service_name" {
  description = "SSO database service name used for cert allow domain."
  type        = string
}

variable "vault_pki_database_sso_issuer_role_path_rest" {
  description = "PKI database SSO intermediate certificate issuer role REST path."
  type        = string
}

variable "vault_database_sso_keycloak_static_role_path_rest" {
  description = "Database Keycloak static role REST path."
  type        = string
}

variable "vault_database_sso_metrics_static_role_path_rest" {
  description = "Database Metrics static role REST path."
  type        = string
}
