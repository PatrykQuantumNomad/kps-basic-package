/**
 * Main resources for Vault management.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

locals {
  namespace = data.terraform_remote_state.gke_man.outputs.kubert_security_namespace
  vault_terraform_script_config_map_name = "create-terraform-user-script"
  vault_terraform_script_name   = "create_terraform_user.sh"
  certs_path                    = "/certs"
  vault_polcies_config_map_name = "vault-policies"
  admin_policy                  = "admin_policy"
  password_policy               = "password_policy"
  policies_path                 = "/policies"
}

# Create config map to store the terrafrom create user scripts
resource "kubernetes_config_map" "terrafrom_user_create_script" {
  metadata {
    name      = local.vault_terraform_script_config_map_name
    namespace = local.namespace
  }
  data = {
      "${local.vault_terraform_script_name}" = templatefile("${path.module}/scripts/terraform_user_script.tftpl", {
        project_id                     = var.project_id
        region                         = var.region
        access_token                   = data.google_service_account_access_token.default.access_token
        vault_root_token_secret_name   = data.terraform_remote_state.vault.outputs.vault_root_token_secret_name
        vault_url                      = data.terraform_remote_state.vault.outputs.vault_url
        password_policy_name           = var.password_policy
        admin_policy_name              = var.admin_policy
        terraform_user                 = var.terraform_user
        certs_path                     = local.certs_path
        admin_policy_path              = "${local.policies_path}/${local.admin_policy}"
        password_policy_path           = "${local.policies_path}/${local.password_policy}"
        terraform_user_secret_name     = var.terraform_user_secret_name
        terraform_password_secert_name = var.terraform_password_secret_name
      })
  }
}


# create config map to store policies
resource "kubernetes_config_map" "vault_policies" {
  metadata {
    name      = local.vault_polcies_config_map_name
    namespace = local.namespace
  }
  data = {
      "${local.admin_policy}" = "${file("${path.module}/scripts/admin_policy.hcl")}"
      "${local.password_policy}" = "${file("${path.module}/scripts/password_policy.hcl")}"
  }
}


# Create a job to create Terraform user in Vault
resource "kubernetes_job" "create_terraform_user" {
  metadata {
    name = "vault-auth-terraform-user"
    namespace = local.namespace
  }
  spec {
    parallelism = 1
    completions = 1
    template {
      metadata {
        name = "vault-auth-terraform-user"
      }
      spec {
        container {
          name  = "job"
          image = var.kube_job_image
          args  = ["/bin/bash", "-c", "/scripts/${local.vault_terraform_script_name}"]
          volume_mount {
            name = "certs"
            mount_path = local.certs_path
            read_only = true
          }
          volume_mount {
            name = "scripts"
            mount_path = "/scripts"
          }
          volume_mount {
            name = "policies"
            mount_path = local.policies_path
          }
        }
        volume {
          name = "certs"
          secret {
            secret_name = data.terraform_remote_state.vault.outputs.vault_client_tls_secret_name
          }
        }
        volume {
          name = "scripts"
          config_map {
            name = local.vault_terraform_script_config_map_name
            default_mode = "0777"
          }
        }
        volume {
          name = "policies"
          config_map {
            name = local.vault_polcies_config_map_name
          }
        }
        restart_policy = "Never"
      }
    }
    backoff_limit = 4
  }
  wait_for_completion = true
  timeouts {
    create = "5m"
    update = "5m"
  }
}
