/**
 * Main resources for postgresql deployment.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

locals {
  namespace = data.terraform_remote_state.gke_man.outputs.kubert_sso_namespace

  service_name = data.terraform_remote_state.vault_config.outputs.pki_database_sso_service_name

  primary_configuration = <<EOF
primary:
  name: primary
  configuration: |-
    timezone=${var.audit_config.logTimezone}
EOF
}

# Deploy PostgreSQL chart
resource "helm_release" "postgresql" {
  repository       = "oci://registry-1.docker.io/bitnamicharts"
  chart            = "postgresql"

  name             = var.chart_release_name
  version          = var.chart_version
  namespace        = local.namespace
  timeout          = 600

  # helm values
  values = [
    "${file("values.yaml")}",
    local.primary_configuration,
    yamlencode({primary={resources=var.primary_resources}})
  ]

  set {
    name  = "fullnameOverride"
    value = local.service_name
  }

  # Storage config
  set {
    name  = "primary.storageClass"
    value = data.terraform_remote_state.gke_man.outputs.storageclass_standard_retain_wait
  }
  set {
    name  = "primary.size"
    value = var.primary_storage_size
  }

  # TLS config
  set {
    name  = "tls.certificatesSecret"
    value = data.terraform_remote_state.es_man.outputs.database_sso_tls_secret_name
  }
  set {
    name  = "tls.certFilename"
    value = var.tls_config.tls_crt
  }
  set {
    name  = "tls.certKeyFilename"
    value = var.tls_config.tls_key
  }
  set {
    name  = "tls.certCAFilename"
    value = var.tls_config.tls_ca
  }

  # Audit config
  set {
    name  = "audit.logHostname"
    value = var.audit_config.logHostname
  }
  set {
    name  = "audit.logConnections"
    value =  var.audit_config.logConnections
  }
  set {
    name  = "audit.logDisconnections"
    value =  var.audit_config.logDisconnections
  }
  set {
    name  = "audit.clientMinMessages"
    value =  var.audit_config.clientMinMessages
  }
  set {
    name  = "audit.logTimezone"
    value =  var.audit_config.logTimezone
  }

  # Backup
  set {
    name  = "backup.enabled"
    value = var.backup_config.enabled
  }
  set {
    name  = "backup.cronjob.schedule"
    value = var.backup_config.schedule
  }
  set {
    name  = "backup.cronjob.timeZone"
    value = var.backup_config.timeZone
  }
  set {
    name  = "backup.cronjob.storage.storageClass"
    value = data.terraform_remote_state.gke_man.outputs.storageclass_standard_retain_immediate
  }
  set {
    name  = "backup.cronjob.storage.size"
    value = var.backup_config.storageSize
  }

  # Auth
  set {
    name  = "auth.postgresPassword"
    value = var.auth_config_temp_password
  }

}
