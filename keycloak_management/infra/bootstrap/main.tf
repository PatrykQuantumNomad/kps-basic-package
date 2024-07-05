/**
 * Main resources for Keycloak config bootstrap.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

# Execute a job to create TF KC client
module "kc_job_create_tf_client" {
  source = "../../../../../../../modules/vault_job"
  name_prefix = "kc-create-tf-client"
  kube_job_image = var.kube_job_image
  namespace = data.terraform_remote_state.gke_man_after.outputs.kubert_sso_namespace
  vault_url = data.terraform_remote_state.vault.outputs.vault_url
  vault_kubernetes_auth_role = data.terraform_remote_state.vault_config.outputs.generic_kubernetes_vault_auth_role_name
  vault_tls_secret_name = data.terraform_remote_state.vault.outputs.vault_client_tls_secret_name
  script_path = "${path.module}/scripts/create_terraform_client.tftpl"
  script_args = {
    vault_kv_mount_path            = data.terraform_remote_state.vault_config.outputs.vault_kv_2_path
    vault_kv_keycloak_admin_path   = data.terraform_remote_state.vault_config.outputs.kv_keycloak_admin_cred
    keycloak_realm                 = "master"
    keycloak_admin_user            = data.terraform_remote_state.keycloak.outputs.keycloak_admin_username
    keycloak_url                   = "https://${data.terraform_remote_state.keycloak.outputs.keycloak_domain}"
    terraform_client_id            = var.terraform_client_id
    keycloak_client_terraform_path = var.keycloak_client_terraform_path
  }
  use_linkerd_await = true
}
