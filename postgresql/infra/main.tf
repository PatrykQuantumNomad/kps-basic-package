/**
 * Main resources for postgresql deployment.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {
  namespace = data.terraform_remote_state.gke_man.outputs.kubert_sso_namespace

  service_name = data.terraform_remote_state.vault_config.outputs.pki_database_sso_service_name

  extra_env_vars = <<EOF
primary:
  extraEnvVars:
    - name: POSTGRESQL_TIMEZONE
      value: "${var.audit_config.logTimezone}"
EOF

  primary_pg_hba_configuration = <<EOF
primary:
  pgHbaConfiguration: |-
    hostssl     all             all             0.0.0.0/0               md5
    hostssl     all             all             ::/0                    md5
    local    all             all                                     md5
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
    local.extra_env_vars,
    local.primary_pg_hba_configuration,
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

  # Auth
  set {
    name  = "auth.postgresPassword"
    value = var.auth_config.postgresPassword
  }
  set {
    name  = "auth.database"
    value = var.auth_config.database
  }
  set {
    name  = "auth.username"
    value = var.auth_config.username
  }
  set {
    name  = "auth.password"
    value = var.auth_config.password
  }
}
