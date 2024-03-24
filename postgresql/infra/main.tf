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
  namespace = data.terraform_remote_state.gke_man.outputs.kubert_sso_namespace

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
    local    all             all                                     md5
EOF

  # using temp password to create the database, the credentials will be immediately rotated after deployment.
  initdb = <<EOF
primary:
  initdb:
    scripts:
      create_keycloak_database.sh: |
        #!/bin/bash
        set -o errexit -o nounset -o pipefail -o xtrace
        echo "Executing custom script."

        cat << EOT > "$${POSTGRESQL_PGHBA_FILE}"
        local    all        all                     trust
        hostssl  all        all       0.0.0.0/0     trust
        hostssl  all        all       ::/0          trust
        EOT

        pg_ctl reload

        export PGPASSWORD=${var.auth_config.postgresPassword}
        USERNAME=${var.auth_config.username}
        PASSWORD=${var.auth_config.password}
        DATABASE=${var.auth_config.database}
        psql -U postgres -p $${POSTGRESQL_PORT_NUMBER} -c "DO \$\$
        BEGIN
            IF NOT EXISTS (
                SELECT FROM pg_catalog.pg_roles WHERE rolname = '$${USERNAME}') THEN
                CREATE ROLE $${USERNAME} WITH LOGIN PASSWORD '$${PASSWORD}';
            END IF;
        END
        \$\$;"
        db_exists=$(psql -U postgres -p $${POSTGRESQL_PORT_NUMBER} -tAc "SELECT 1 FROM pg_database WHERE datname = '$${DATABASE}'")
        if [ "$db_exists" != "1" ]; then
            psql -U postgres -p $${POSTGRESQL_PORT_NUMBER} -c "CREATE DATABASE \"$${DATABASE}\""
        fi
        psql -U postgres -p $${POSTGRESQL_PORT_NUMBER} -d "$${DATABASE}" -c "GRANT ALL PRIVILEGES ON DATABASE \"$${DATABASE}\" TO \"$${USERNAME}\";"
        psql -U postgres -p $${POSTGRESQL_PORT_NUMBER} -d "$${DATABASE}" -c "GRANT ALL ON SCHEMA public TO \"$${USERNAME}\";",
        psql -U postgres -p $${POSTGRESQL_PORT_NUMBER} -d "$${DATABASE}" -c "GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO \"$${USERNAME}\";"
        psql -U postgres -p $${POSTGRESQL_PORT_NUMBER} -d "$${DATABASE}" -c "GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO \"$${USERNAME}\";"
        psql -U postgres -p $${POSTGRESQL_PORT_NUMBER} -d "$${DATABASE}" -c "GRANT ALL PRIVILEGES ON ALL FUNCTIONS IN SCHEMA public TO \"$${USERNAME}\";"
        psql -U postgres -p $${POSTGRESQL_PORT_NUMBER} -c "ALTER ROLE postgres WITH PASSWORD '${var.auth_config.postgresPassword}'"

        cat << EOT > "$${POSTGRESQL_PGHBA_FILE}"
        local    all        all                     md5
        hostssl  all        all       0.0.0.0/0     md5
        hostssl  all        all       ::/0          md5
        EOT

        pg_ctl reload

        echo "Keycloak database and user have been created and configured. Postgres user password has been updated."
EOF

  reloader = <<EOF
primary:
  annotations:
    reloader.stakater.com/reload: "${data.terraform_remote_state.es_man.outputs.database_sso_tls_secret_name}"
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
