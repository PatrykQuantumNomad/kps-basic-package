locals {
  namespace = data.terraform_remote_state.gke_man.outputs.kubert_security_namespace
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
            name = local.vault_polices_config_map_name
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
