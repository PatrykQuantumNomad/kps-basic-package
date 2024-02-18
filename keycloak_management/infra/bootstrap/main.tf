
# Execute a job to create TF KC client
module "kc_job_create_tf_client" {
  source = "../../../../../../../modules/vault_job"
  name_prefix = "kc-create-tf-client"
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
