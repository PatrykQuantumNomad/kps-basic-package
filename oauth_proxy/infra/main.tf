/**
 * Main resources for Keycloak deployment.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {
  namespace = data.terraform_remote_state.gke_man.outputs.kubert_sso_namespace
}

# Deploy keycloak chart
resource "helm_release" "oauth_proxy" {
  repository       = "https://oauth2-proxy.github.io/manifests"
  chart            = "oauth2-proxy"

  name             = var.chart_release_name
  version          = var.chart_version
  namespace        = local.namespace

  values = [
    "${file("values.yaml")}",
    yamlencode({resources=var.resources}),
    local.ingress,
    yamlencode(local.topologySpreadConstraints),
    local.extra_vars,
    local.reloader
  ]

  # Database config
  set {
    name = "externalDatabase.existingSecret"
    value = data.terraform_remote_state.es_man.outputs.keycloak_database_secret_name
  }
  set {
    name = "externalDatabase.existingSecretHostKey"
    value = data.terraform_remote_state.es_man.outputs.keycloak_database_secret_keys.host_key
  }
  set {
    name = "externalDatabase.existingSecretPortKey"
    value = data.terraform_remote_state.es_man.outputs.keycloak_database_secret_keys.port_key
  }
  set {
    name = "externalDatabase.existingSecretUserKey"
    value = data.terraform_remote_state.es_man.outputs.keycloak_database_secret_keys.user_key
  }
  set {
    name = "externalDatabase.existingSecretDatabaseKey"
    value = data.terraform_remote_state.es_man.outputs.keycloak_database_secret_keys.database_key
  }
  set {
    name = "externalDatabase.existingSecretPasswordKey"
    value = data.terraform_remote_state.es_man.outputs.keycloak_database_secret_keys.password_key
  }

  # Admin user config
  set {
    name = "auth.adminUser"
    value = var.admin_username
  }
  set {
    name = "auth.existingSecret"
    value = data.terraform_remote_state.es_man.outputs.keycloak_admin_secret_name
  }
  set {
    name = "auth.passwordSecretKey"
    value = "admin-password"
  }
}
