/**
 * Terraform Configuration for Vault Jobs.
 * This configuration file manages and execute Kubernetes jobs for creating
 * and storing passwords and API keys using HashiCorp Vault.
 * It includes jobs for Keycloak admin, Grafana admin,
 * and Slack API credentials.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {
  kv_keycloak_admin_name = "keycloak-admin-cred"
  kv_grafana_admin_name = "grafana-admin-password"
  kv_langflow_admin_name = "langflow-ide-admin-password"

  kv_slack_api = {
    slack_api_info      = var.kv_slack_api_info,
    slack_api_warning   = var.kv_slack_api_warning,
    slack_api_critical  = var.kv_slack_api_critical
  }

  slack_api_vars = {
    slack_api_info      = var.slack_api_info,
    slack_api_warning   = var.slack_api_warning,
    slack_api_critical  = var.slack_api_critical
  }
}

# Execute a job to create and store password for Keycloak admin
module "vault_job_kv_keycloak_password" {
  source = "../../../../../../../modules/vault_job"
  name_prefix = "keycloak-admin-cred"
  kube_job_image = var.kube_job_image
  namespace = local.namespace
  vault_url = data.terraform_remote_state.vault.outputs.vault_url
  vault_kubernetes_auth_role = vault_kubernetes_auth_backend_role.kube_role_config.role_name
  vault_tls_secret_name = local.vault_tls_secret_name
  script_path = "${path.module}/scripts/create_password_kv.tftpl"
  script_args = {
        vault_kv_mount_path            = vault_mount.kv_v2.path
        password_policy_name           = local.password_policy
      }
  job_args_additional = [local.kv_keycloak_admin_name]
}

# Execute a job to rotate root database password for SSO database
module "vault_job_database_sso_rotate_root" {
  count   = var.configure_sso_database ? 1 : 0
  source = "../../../../../../../modules/vault_job"
  name_prefix = "database-sso-rotate-root"
  kube_job_image = var.kube_job_image
  namespace = local.namespace
  vault_url = data.terraform_remote_state.vault.outputs.vault_url
  vault_kubernetes_auth_role = vault_kubernetes_auth_backend_role.kube_role_config.role_name
  vault_tls_secret_name = local.vault_tls_secret_name
  script_path = "${path.module}/scripts/database_rotate_root.tftpl"
  script_args = {
        vault_database_mount_path = vault_mount.database[0].path
        database_connection_name  = vault_database_secret_backend_connection.postgres_sso[0].name
      }
}

# Execute a job to create and store password for Grafana admin
module "vault_job_kv_grafana_password" {
  source = "../../../../../../../modules/vault_job"
  name_prefix = "grafana-admin-cred"
  kube_job_image = var.kube_job_image
  namespace = local.namespace
  vault_url = data.terraform_remote_state.vault.outputs.vault_url
  vault_kubernetes_auth_role = vault_kubernetes_auth_backend_role.kube_role_config.role_name
  vault_tls_secret_name = local.vault_tls_secret_name
  script_path = "${path.module}/scripts/create_password_kv.tftpl"
  script_args = {
        vault_kv_mount_path            = vault_mount.kv_v2.path
        password_policy_name           = local.password_policy
      }
  job_args_additional = [local.kv_grafana_admin_name]
}

# Execute a job to create and store slack api
module "vault_job_kv_slack_api_info" {
  source = "../../../../../../../modules/vault_job"
  for_each = local.kv_slack_api

  name_prefix = replace(lower(each.key), "_", "-")
  kube_job_image = var.kube_job_image
  namespace = local.namespace
  vault_url = data.terraform_remote_state.vault.outputs.vault_url
  vault_kubernetes_auth_role = vault_kubernetes_auth_backend_role.kube_role_config.role_name
  vault_tls_secret_name = local.vault_tls_secret_name
  script_path = "${path.module}/scripts/create_api_key_kv.tftpl"
  script_args = {
        vault_kv_mount_path            = vault_mount.kv_v2.path
      }
  job_args_additional = [each.value, local.slack_api_vars[each.key]]
}

# Execute a job to create and store OpenAI API
module "vault_job_kv_lobechat_openai_api_info" {
  source = "../../../../../../../modules/vault_job"
  name_prefix = "lobechat-openai-api-key"
  kube_job_image = var.kube_job_image
  namespace = local.namespace
  vault_url = data.terraform_remote_state.vault.outputs.vault_url
  vault_kubernetes_auth_role = vault_kubernetes_auth_backend_role.kube_role_config.role_name
  vault_tls_secret_name = local.vault_tls_secret_name
  script_path = "${path.module}/scripts/create_api_key_kv.tftpl"
  script_args = {
        vault_kv_mount_path            = vault_mount.kv_v2.path
      }
  job_args_additional = [var.kv_lobechat_openai_api_key, var.lobechat_openai_api_key]
}

# Execute a job to create and store Anthropic API
module "vault_job_kv_lobechat_anthropic_api_info" {
  source = "../../../../../../../modules/vault_job"
  name_prefix = "lobechat-anthropic-api-key"
  kube_job_image = var.kube_job_image
  namespace = local.namespace
  vault_url = data.terraform_remote_state.vault.outputs.vault_url
  vault_kubernetes_auth_role = vault_kubernetes_auth_backend_role.kube_role_config.role_name
  vault_tls_secret_name = local.vault_tls_secret_name
  script_path = "${path.module}/scripts/create_api_key_kv.tftpl"
  script_args = {
        vault_kv_mount_path            = vault_mount.kv_v2.path
      }
  job_args_additional = [var.kv_lobechat_anthropic_api_key, var.lobechat_anthropic_api_key]
}

# Execute a job to create and store password for Lobechat access key
module "vault_job_kv_lobechat_password" {
  source = "../../../../../../../modules/vault_job"
  name_prefix = "lobechat-admin-cred"
  kube_job_image = var.kube_job_image
  namespace = local.namespace
  vault_url = data.terraform_remote_state.vault.outputs.vault_url
  vault_kubernetes_auth_role = vault_kubernetes_auth_backend_role.kube_role_config.role_name
  vault_tls_secret_name = local.vault_tls_secret_name
  script_path = "${path.module}/scripts/create_password_kv.tftpl"
  script_args = {
        vault_kv_mount_path            = vault_mount.kv_v2.path
        password_policy_name           = local.password_policy
      }
  job_args_additional = [var.kv_lobechat_access_key]
}

# Execute a job to create and store Google oauth credentials
module "vault_job_kv_google_oauth" {
  source = "../../../../../../../modules/vault_job"
  name_prefix = "google-auth-cred"
  kube_job_image = var.kube_job_image
  namespace = local.namespace
  vault_url = data.terraform_remote_state.vault.outputs.vault_url
  vault_kubernetes_auth_role = vault_kubernetes_auth_backend_role.kube_role_config.role_name
  vault_tls_secret_name = local.vault_tls_secret_name
  script_path = "${path.module}/scripts/create_client_kv.tftpl"
  script_args = {
        vault_kv_mount_path            = vault_mount.kv_v2.path
      }
  job_args_additional = [var.google_oauth_client_path, var.google_oauth_client_id, var.google_oauth_client_secret]
}

# Execute a job to rotate root database password for Langflow database
module "vault_job_database_langflow_rotate_root" {
  count   = var.configure_langflow_database ? 1 : 0
  source = "../../../../../../../modules/vault_job"
  name_prefix = "database-langflow-rotate-root"
  kube_job_image = var.kube_job_image
  namespace = local.namespace
  vault_url = data.terraform_remote_state.vault.outputs.vault_url
  vault_kubernetes_auth_role = vault_kubernetes_auth_backend_role.kube_role_config.role_name
  vault_tls_secret_name = local.vault_tls_secret_name
  script_path = "${path.module}/scripts/database_rotate_root.tftpl"
  script_args = {
        vault_database_mount_path = vault_mount.database[0].path
        database_connection_name  = vault_database_secret_backend_connection.postgres_langflow[0].name
      }
}


# Execute a job to create and store password for Langflow IDE Admin user
module "vault_job_kv_langflow_ide_admin_password" {
  source = "../../../../../../../modules/vault_job"
  name_prefix = "langflow-ide-admin-cred"
  kube_job_image = var.kube_job_image
  namespace = local.namespace
  vault_url = data.terraform_remote_state.vault.outputs.vault_url
  vault_kubernetes_auth_role = vault_kubernetes_auth_backend_role.kube_role_config.role_name
  vault_tls_secret_name = local.vault_tls_secret_name
  script_path = "${path.module}/scripts/create_password_kv.tftpl"
  script_args = {
        vault_kv_mount_path            = vault_mount.kv_v2.path
        password_policy_name           = local.password_policy
      }
  job_args_additional = [local.kv_langflow_admin_name]
}
