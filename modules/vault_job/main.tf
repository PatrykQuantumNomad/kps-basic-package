/**
 * Main resources for Vault Job module
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {
  certs_path = "/certs"
  config_map_script_name = "run.sh"
  linkerd_await_args = var.use_linkerd_await ? ["/kubert/linkerd-await", "--shutdown", "--"] : ["/bin/bash","-c"]
  script_with_args = ["/scripts/${local.config_map_script_name}${
                              length(var.job_args_additional) > 0 ? " ${join(" ", var.job_args_additional)}" : ""
                            }"]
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
        init_container {
          name = "create-log-file"
          image = "busybox:1.36.1"
          command = ["/bin/sh", "-c"]
          args = ["touch /tmp/logfile.log"]
          volume_mount {
            name = "logs"
            mount_path = "/tmp"
          }
        }
        container {
          name = "job-logs"
          image = "busybox:1.36.1"
          args = [
            "/bin/sh",
            "-c",
            "tail -f /tmp/logfile.log & tail_pid=$!; while true; do if test -f /tmp/job-complete; then echo 'Job complete file found, exiting...'; kill $tail_pid; wait $tail_pid; exit 0; else sleep 1; fi; done"
          ]
          volume_mount {
            name = "logs"
            mount_path = "/tmp"
          }
        }
        container {
          name   = "job"
          image = var.kube_job_image
          args  = concat(local.linkerd_await_args, local.script_with_args)
          env {
            name = "LOG_FILE"
            value = "/tmp/logfile.log"
          }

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
            name = "logs"
            mount_path = "/tmp"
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
        volume {
          name = "logs"
          empty_dir {}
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
