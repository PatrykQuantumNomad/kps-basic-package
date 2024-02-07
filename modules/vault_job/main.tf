/**
 * Main resources for Vault Job module
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {
  certs_path = "/certs"
  config_map_script_name = "run.sh"
}

resource "kubernetes_config_map" "script" {
  metadata {
    name      = "${var.name_prefix}-cm"
    namespace = var.namespace
  }

  data = {
      "${local.config_map_script_name}" = templatefile(var.script_path, merge({
        vault_url                      = var.vault_url
        certs_path                     = local.certs_path
      },var.script_args))
  }
}

resource "kubernetes_job" "script_job" {
  metadata {
    name      = "${var.name_prefix}-job"
    namespace = var.namespace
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
          "vault.hashicorp.com/role" = "${var.vault_kubernetes_auth_role}"
          "vault.hashicorp.com/ca-cert" = "/vault/tls/ca.crt"
          "vault.hashicorp.com/client-cert" = "/vault/tls/tls.crt"
          "vault.hashicorp.com/client-key" = "/vault/tls/tls.key"
          "vault.hashicorp.com/tls-secret" = "${var.vault_tls_secret_name}"
          "vault.hashicorp.com/agent-inject-token" = "true"
          "vault.hashicorp.com/agent-run-as-user" = 10000
          "vault.hashicorp.com/agent-run-as-group" = 10000
        }
      }
      spec {
        security_context {
          run_as_user = 10000
          run_as_group = 10000
        }
        container {
          name    = "job"
          image   = var.kube_job_image
          command = ["/bin/bash", "-c"]
          args    = ["/scripts/${local.config_map_script_name} ${join(" ", var.job_args_additional)})"]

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
            secret_name = var.vault_tls_secret_name
          }
        }
        volume {
          name = "scripts"
          config_map {
            name = kubernetes_config_map.script.metadata[0].name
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
