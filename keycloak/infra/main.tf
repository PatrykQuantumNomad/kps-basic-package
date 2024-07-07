/**
 * Main resources for Keycloak deployment.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {
  namespace = data.terraform_remote_state.gke_man_after.outputs.kubert_sso_namespace

  ingress = <<EOF
ingress:
  enabled: true
  pathType: ImplementationSpecific
  path: "{{ .Values.httpRelativePath }}"
  ingressClassName: "${data.terraform_remote_state.ingress.outputs.ingress_class_name}"
  tls: true
  servicePort: http
  hostname: "${var.keycloak_domain}"
  annotations:
    "nginx.ingress.kubernetes.io/proxy-buffer-size": "128k"
    "external-dns.alpha.kubernetes.io/hostname": "${var.keycloak_domain}."
    "cert-manager.io/cluster-issuer": ${data.terraform_remote_state.certs.outputs.letsencrypt_cluster_issuer_prod}
    "nginx.ingress.kubernetes.io/server-snippet": |
        location ~* /auth/realms/[^/]+/metrics {
            return 444;
        }
    "nginx.ingress.kubernetes.io/limit-rps": "15"
    "nginx.ingress.kubernetes.io/enable-cors": "true"
    "nginx.ingress.kubernetes.io/cors-allow-methods": "*"
    "nginx.ingress.kubernetes.io/cors-allow-origin": "https://${var.keycloak_domain}"
    "nginx.ingress.kubernetes.io/cors-allow-credentials": "true"
    "nginx.ingress.kubernetes.io/configuration-snippet": |
        more_clear_headers "Server";
        more_clear_headers "X-Powered-By";
        more_set_headers "X-Frame-Options SAMEORIGIN";
        more_set_headers "X-Xss-Protection: 1; mode=block";
        more_set_headers "X-Content-Type-Options: nosniff";
        more_set_headers "X-Permitted-Cross-Domain-Policies: none";
        more_set_headers "Referrer-Policy: no-referrer";
        more_set_headers "Content-Security-Policy: img-src 'self' data:; font-src 'self' data:; script-src 'unsafe-inline' 'self'; style-src 'unsafe-inline' 'self'; default-src https://${var.keycloak_domain}";
        more_set_headers "Permissions-Policy: accelerometer=(),autoplay=(),camera=(),display-capture=(),document-domain=(),encrypted-media=(),fullscreen=(),geolocation=(),gyroscope=(),magnetometer=(),microphone=(),midi=(),payment=(),picture-in-picture=(),publickey-credentials-get=(),screen-wake-lock=(),sync-xhr=(self),usb=(),web-share=(self),xr-spatial-tracking=()";
EOF

  extra_vars = <<EOF
extraEnvVars:
  - name: KEYCLOAK_DATABASE_VENDOR
    value: postgresql
  - name: "KEYCLOAK_JDBC_PARAMS"
    value: "&ssl=true&sslmode=verify-ca&sslrootcert=/certs/ca.crt"
  - name: KEYCLOAK_HOSTNAME
    value: "${var.keycloak_domain}"
  - name: KEYCLOAK_ENABLE_HEALTH_ENDPOINTS
    value: "true"
  - name: KEYCLOAK_ROOT_LOG_LEVEL
    value: "INFO"
  - name: KEYCLOAK_EXTRA_ARGS_PREPENDED
    value: "--spi-events-listener-jboss-logging-success-level=info --spi-events-listener-jboss-logging-error-level=info --spi-events-store-jpa-max-field-length=2500"

extraVolumeMounts:
  - name: database-sso-tls
    mountPath: /certs
  - name: theme
    mountPath: /opt/bitnami/keycloak/themes/kubert-theme
extraVolumes:
  - name: database-sso-tls
    secret:
      secretName: "${data.terraform_remote_state.es_man.outputs.database_sso_tls_secret_name}"
  - name: theme
    emptyDir: {}
initContainers:
  - name: theme-provider
    image: ${var.keycloak_theme_image}
    imagePullPolicy: IfNotPresent
    securityContext:
          allowPrivilegeEscalation: false
          capabilities:
            drop:
            - ALL
          privileged: false
          readOnlyRootFilesystem: false
          runAsNonRoot: true
          runAsUser: 1001
          seccompProfile:
            type: RuntimeDefault
    args:
      - sh
      - -c
      - |
        echo "Copying theme..."
        cp -R /kubert_theme/* /theme
    volumeMounts:
      - name: theme
        mountPath: /theme
EOF

  topologySpreadConstraints = {
    "topologySpreadConstraints": [
      {
        "maxSkew": 1
        "topologyKey": "topology.kubernetes.io/zone"
        "whenUnsatisfiable": "DoNotSchedule"
        "labelSelector": {
          "matchLabels": {
            "app.kubernetes.io/component": "keycloak"
            "app.kubernetes.io/name": var.chart_release_name
            "app.kubernetes.io/instance": var.chart_release_name
          }
        }
      }
    ]
  }

  reloader = <<EOF
commonAnnotations:
  secret.reloader.stakater.com/reload: "${data.terraform_remote_state.es_man.outputs.database_sso_tls_secret_name},${data.terraform_remote_state.es_man.outputs.keycloak_database_secret_name},${data.terraform_remote_state.es_man.outputs.keycloak_admin_secret_name}"
EOF

  metrics = <<EOF
metrics:
  enabled: ${var.enable_metrics}
  serviceMonitor:
    enabled: ${var.enable_metrics}
  prometheusRule:
    enabled: ${var.enable_metrics}
EOF


}

# Deploy keycloak chart
resource "helm_release" "keycloak" {
  repository       = "oci://registry-1.docker.io/bitnamicharts"
  chart            = "keycloak"

  name             = var.chart_release_name
  version          = var.chart_version
  namespace        = local.namespace
  recreate_pods    = true

  values = [
    "${file("values.yaml")}",
    yamlencode({resources=var.resources}),
    local.ingress,
    yamlencode(local.topologySpreadConstraints),
    local.extra_vars,
    local.reloader,
    local.metrics,
    var.enable_metrics ? local.rules: "",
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

  # Metrics
  dynamic "set" {
    for_each = var.enable_metrics ? [1] : []
    content {
      name  = "metrics.serviceMonitor.labels.${data.terraform_remote_state.prom_stack[0].outputs.prometheus_selector_key}"
      value = data.terraform_remote_state.prom_stack[0].outputs.prometheus_selector_value
    }
  }
  dynamic "set" {
    for_each = var.enable_metrics ? [1] : []
    content {
      name  = "metrics.prometheusRule.labels.${data.terraform_remote_state.prom_stack[0].outputs.prometheus_selector_key}"
      value = data.terraform_remote_state.prom_stack[0].outputs.prometheus_selector_value
    }
  }
}
