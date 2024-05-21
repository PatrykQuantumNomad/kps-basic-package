locals {
  kv_keycloak_admin_name = "keycloak-admin-cred"
  kv_grafana_admin_name = "grafana-admin-password"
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

# Execute a job to rotate root database password
module "vault_job_database_sso_rotate_root" {
  source = "../../../../../../../modules/vault_job"
  name_prefix = "database-sso-rotate-root"
  kube_job_image = var.kube_job_image
  namespace = local.namespace
  vault_url = data.terraform_remote_state.vault.outputs.vault_url
  vault_kubernetes_auth_role = vault_kubernetes_auth_backend_role.kube_role_config.role_name
  vault_tls_secret_name = local.vault_tls_secret_name
  script_path = "${path.module}/scripts/database_rotate_root.tftpl"
  script_args = {
        vault_database_mount_path = vault_mount.database.path
        database_connection_name  = vault_database_secret_backend_connection.postgres_sso.name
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
