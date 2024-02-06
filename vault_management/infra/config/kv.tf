locals {
  certs_path = "/certs"
  vault_kv_script_config_map_name = "kv-script-config-map"
  vault_kv_script_name   = "create_password_kv.sh"
  vault_tls_secret_name  = data.terraform_remote_state.vault.outputs.vault_client_tls_secret_name

  kv_keycloak_admin_name = "keycloak-admin-cred"
}

# Create config map to store the terraform create user scripts
resource "kubernetes_config_map" "terraform_user_create_script" {
  metadata {
    name      = local.vault_kv_script_config_map_name
    namespace = local.namespace
  }
  data = {
      "${local.vault_kv_script_name}" = templatefile("${path.module}/scripts/create_password_kv.tftpl", {
        vault_url                      = data.terraform_remote_state.vault.outputs.vault_url
        certs_path                     = local.certs_path
        vault_kv_mount_path            = vault_mount.kv_v2.path
        password_policy_name           = local.password_policy
      })
  }
}


# Create a job to create Terraform user in Vault
resource "kubernetes_job" "kv_keycloak_admin_password" {
  metadata {
    name = "kv-keycloak-admin-password-job"
    namespace = local.namespace
  }
  spec {
    parallelism = 1
    completions = 1
    template {
      metadata {
        annotations = {
          "vault.hashicorp.com/agent-inject" = "true"
          "vault.hashicorp.com/agent-init-first" = "true"
          "vault.hashicorp.com/agent-pre-populate-only" = "true"
          "vault.hashicorp.com/role" = "${vault_kubernetes_auth_backend_role.kube_role_config.role_name}"
          "vault.hashicorp.com/ca-cert" = "/vault/tls/ca.crt"
          "vault.hashicorp.com/client-cert" = "/vault/tls/tls.crt"
          "vault.hashicorp.com/client-key" = "/vault/tls/tls.key"
          "vault.hashicorp.com/tls-secret" = "${local.vault_tls_secret_name}"
          "vault.hashicorp.com/agent-inject-token" = "true"
          "vault.hashicorp.com/agent-inject-token-uid" = 10000
          "vault.hashicorp.com/agent-inject-token-gid" = 10000
        }
      }
      spec {
        security_context {
          run_as_user = 10000
          run_as_group = 10000
        }
        container {
          name  = "job"
          image = var.kube_job_image
          command = ["/bin/bash", "-c"]
          args  = ["/scripts/${local.vault_kv_script_name} ${local.kv_keycloak_admin_name}"]
          volume_mount {
            name = "certs"
            mount_path = local.certs_path
            read_only = true
          }
          volume_mount {
            name = "scripts"
            mount_path = "/scripts"
          }
        }
        volume {
          name = "certs"
          secret {
            secret_name = local.vault_tls_secret_name
          }
        }
        volume {
          name = "scripts"
          config_map {
            name = local.vault_kv_script_config_map_name
            default_mode = "0777"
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
