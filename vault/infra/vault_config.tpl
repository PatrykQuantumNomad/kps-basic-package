server:
  ha:
    raft:
      config: |
          ui = true

          listener "tcp" {
            tls_disable = 0
            address = "[::]:8200"
            cluster_address = "[::]:8201"

            tls_cert_file      = "${vault_cert_path}/tls.crt"
            tls_key_file       = "${vault_cert_path}/tls.key"

            tls_require_and_verify_client_cert = "true"
            tls_client_ca_file = "${vault_cert_path}/ca.crt"
          }

          %{ if enable_metrics }
          telemetry {
            prometheus_retention_time = "${prometheus_retention_time}"
            disable_hostname          = true
          }
          %{ endif }

          storage "raft" {
            path = "${vault_data_mount_path}"
            retry_join {
              auto_join = "provider=k8s label_selector=\"app.kubernetes.io/name=${fullname_override},component=server\" namespace=\"${namespace}\""
              auto_join_port = 8200
              leader_tls_servername = "${fullname_override}"
              auto_join_scheme = "https"
              leader_ca_cert_file = "${vault_cert_path}/ca.crt"
              leader_client_cert_file = "${vault_cert_path}/tls.crt"
              leader_client_key_file = "${vault_cert_path}/tls.key"
            }
          }

          service_registration "kubernetes" {}

          seal "gcpckms" {
              credentials = "/vault/kms/${sa_secret_key_name}"
              project     = "${key_project}"
              region      = "${key_region}"
              key_ring    = "${keyring}"
              crypto_key  = "${key_name}"
          }
  volumes:
    - name: "certs"
      secret:
        secretName: "${vault_server_cert_secret_name}"
    - name: "kms"
      secret:
        secretName: "${sa_secret_name}"
    - name: "scripts"
      configMap:
        name: "${vault_init_script_config_name}"
        defaultMode: 0777
    %{ if configure_sso_database }
    - name: "database-sso"
      secret:
        secretName: "${database_sso_tls_secret_name}"
    %{ endif }
    %{ if configure_langflow_database }
    - name: "database-langflow"
      secret:
        secretName: "${database_langflow_tls_secret_name}"
    %{ endif }
  volumeMounts:
    - name: "certs"
      readOnly: true
      mountPath: "${vault_cert_path}/"
    - name: "kms"
      readOnly: true
      mountPath: "/vault/kms"
    - name: "scripts"
      mountPath: "/vault/scripts"
    %{ if configure_sso_database }
    - name: "database-sso"
      readOnly: true
      mountPath: "${database_sso_volume_mount_path}"
    %{ endif }
    %{ if configure_langflow_database }
    - name: "database-langflow"
      readOnly: true
      mountPath: "${database_langflow_volume_mount_path}"
    %{ endif }
  extraEnvironmentVars:
    VAULT_CACERT: "${vault_cert_path}/ca.crt"
    VAULT_CLIENT_CERT: "${vault_cert_path}/tls.crt"
    VAULT_CLIENT_KEY: "${vault_cert_path}/tls.key"
    GOOGLE_APPLICATION_CREDENTIALS: "/vault/kms/${sa_secret_key_name}"
    GOOGLE_REGION: "${key_region}"
    GOOGLE_PROJECT: "${key_project}"
  postStart:
    - /bin/sh
    - -c
    - /vault/scripts/${vault_init_script_file}
