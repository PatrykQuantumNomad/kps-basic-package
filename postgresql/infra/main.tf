/**
 * Terraform configuration for deploying PostgreSQL in Kubernetes.
 *
 * This setup includes configurations for:
 * - TLS for secure connections.
 * - Initial database and user setup for Keycloak, with immediate password rotation for security.
 * - pg_hba.conf for managing connection authentication.
 * - Resource allocations for the PostgreSQL pod.
 * - Integration with reloader for automatic reloads on secret changes.
 *
 * The deployment leverages Helm for managing the PostgreSQL chart within the specified Kubernetes namespace,
 * ensuring secure and efficient database operations tailored for the Kubert SSO environment.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {
  namespace = data.terraform_remote_state.gke_man_after.outputs.kubert_sso_namespace

  service_name = data.terraform_remote_state.vault_config.outputs.pki_database_sso_service_name

  // Custom environment variables for the PostgreSQL Helm chart.
  extra_env_vars = <<EOF
primary:
  extraEnvVars:
    - name: POSTGRESQL_TIMEZONE
      value: "${var.audit_config.logTimezone}"

EOF

  // Custom pg_hba.conf configuration for PostgreSQL.
  primary_pg_hba_configuration = <<EOF
primary:
  pgHbaConfiguration: |-
    hostssl     all             all             0.0.0.0/0               md5
    hostssl     all             all             ::/0                    md5
    local       all             all                                     md5
EOF

  initdb_script = templatefile("${path.module}/scripts/init.tftpl", {
    auth_config_postgresPassword = var.auth_config.postgresPassword
    auth_config_username = var.auth_config.username
    auth_config_password = var.auth_config.password
    auth_config_database = var.auth_config.database
    metrics_username = var.database_metrics_user_username
    metrics_password = var.database_metrics_user_password
  })

  # using temp password to create the database, the credentials will be immediately rotated after deployment.
  initdb = <<EOF
primary:
  initdb:
    scripts:
      create_keycloak_database.sh: |
${indent(8, local.initdb_script)}
EOF

  reloader = <<EOF
primary:
  annotations:
    secret.reloader.stakater.com/reload: "${data.terraform_remote_state.es_man.outputs.database_sso_tls_secret_name}"
EOF
}

# Deploy PostgreSQL using the Helm chart with custom configurations for security and efficiency.
resource "helm_release" "postgresql" {
  repository       = "oci://registry-1.docker.io/bitnamicharts"
  chart            = "postgresql"

  name             = var.chart_release_name
  version          = var.chart_version
  namespace        = local.namespace
  timeout          = 600

  // Compilation of values for the Helm chart, including custom configurations and resource allocations.
  values = [
    "${file("values.yaml")}",
    local.extra_env_vars,
    local.initdb,
    local.primary_pg_hba_configuration,
    yamlencode({primary={resources=var.primary_resources}}),
    local.reloader
  ]

  // Additional configurations set directly, including service name and TLS setup.

  set {
    name  = "fullnameOverride"
    value = local.service_name
  }

  set {
    name  = "service.ports.postgresql"
    value = var.database_port
  }

  # Storage config
  set {
    name  = "primary.persistence.storageClass"
    value = data.terraform_remote_state.gke_man.outputs.storageclass_standard_retain_wait
  }
  set {
    name  = "primary.persistence.size"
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
}
