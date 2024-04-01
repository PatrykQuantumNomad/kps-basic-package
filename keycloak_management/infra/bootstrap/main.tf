# Execute a job to create TF KC client
module "kc_job_create_tf_client" {
  source = "../../../../../../../modules/vault_job"
  name_prefix = "kc-create-tf-client"
  kube_job_image = var.kube_job_image
  namespace = data.terraform_remote_state.gke_man.outputs.kubert_sso_namespace
  vault_url = data.terraform_remote_state.vault.outputs.vault_url
  vault_kubernetes_auth_role = data.terraform_remote_state.vault_config.outputs.generic_kubernetes_vault_auth_role_name
  vault_tls_secret_name = data.terraform_remote_state.vault.outputs.vault_client_tls_secret_name
  script_path = "${path.module}/scripts/create_terraform_client.tftpl"
  script_args = {
    vault_kv_mount_path = data.terraform_remote_state.vault_config.outputs.vault_kv_2_path
    vault_kv_keycloak_admin_path =
  }
}
