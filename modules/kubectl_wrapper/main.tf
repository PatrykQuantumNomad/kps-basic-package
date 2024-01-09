/**
 * Main resources for Kubectl module
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {

  # Context name for the kube config
  context_name = "terraform-kps-${var.cluster_name}"

  # Kube config yaml for kubectl command
  kubeconfig = yamlencode({
    apiVersion      = "v1"
    kind            = "Config"
    current-context = local.context_name
    clusters = [{
      name = var.cluster_name
      cluster = {
        certificate-authority-data = var.cluster_ca_certificate
        server                     = var.kube_host
      }
    }]
    contexts = [{
      name = local.context_name
      context = {
        cluster = var.cluster_name
        user    = local.context_name
      }
    }]
    users = [{
      name = local.context_name
      user = {
        exec = { # Command tailored for GKE
          apiVersion = "client.authentication.k8s.io/v1beta1"
          command = "gke-gcloud-auth-plugin"
        }
      }
    }]
  })
}

resource "null_resource" "kubectl" {

  triggers = {
    always_apply = var.always-apply ? timestamp() : 0
    cmd = replace(var.command, "kubectl", "")
  }

  provisioner "local-exec" {
    interpreter = ["/bin/sh", "-c"]
    command     = <<EOT
    echo "$KUBECONFIG" | base64 -d > /tmp/kubeconfig_temp
    kubectl --kubeconfig /tmp/kubeconfig_temp ${self.triggers.cmd}
    rm /tmp/kubeconfig_temp
    EOT
    environment = {
      KUBECONFIG = base64encode(local.kubeconfig)
    }
  }
}
