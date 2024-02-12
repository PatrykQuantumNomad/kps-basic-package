/**
 * Main resource for external secrets configuration.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {
  database_sso_service_name = data.terraform_remote_state.vault_config.outputs.pki_database_sso_service_name

  namespace_sso = data.terraform_remote_state.gke_man.outputs.kubert_sso_namespace
  namespace_security = data.terraform_remote_state.gke_man.outputs.kubert_security_namespace

  vault_sso_generator_name = "vault-database-sso-pki"
  vault_keycloak_database_name = "vault-keycloak-database-role"

  database_sso_name = data.terraform_remote_state.database_sso.outputs.database_name
  database_sso_port = data.terraform_remote_state.database_sso.outputs.database_port

  vault_secret_store_name = "vault-backend"

  database_sso_data_keys = {
    host_key = "db-host"
    port_key = "db-port"
    database_key = "db-name"
    user_key = "db-username"
    password_key = "db-password"
  }

  kv_keycloak_admin_cred = data.terraform_remote_state.vault_config.outputs.kv_keycloak_admin_cred
}

resource "kubernetes_manifest" "vault_pki_generator" {
  manifest = {
    "apiVersion" = "generators.external-secrets.io/v1alpha1"
    "kind" = "VaultDynamicSecret"
    "metadata" = {
      "name" = local.vault_sso_generator_name
      "namespace" = local.namespace_sso
    }
    "spec" = {
      "method" = "POST"
      "path" = data.terraform_remote_state.vault_config.outputs.vault_pki_database_sso_issuer_role_path
      "parameters" = {
        "common_name" = local.database_sso_service_name
        "alt_names" = join(", ",[
          format("%s",local.database_sso_service_name),
          format("*.%s.%s.svc.cluster.local", local.database_sso_service_name,local.namespace_sso),
          format("%s.%s.svc.cluster.local", local.database_sso_service_name,local.namespace_sso),
          format("*.%s-hl.%s.svc.cluster.local", local.database_sso_service_name,local.namespace_sso),
          format("%s-hl.%s.svc.cluster.local", local.database_sso_service_name,local.namespace_sso)
        ])
        "ip_sans" = "127.0.0.1"
        "format" = "pem"
        "private_key_format" = "pem"
        "ttl" = var.vault_database_sso_tls_ttl
      }
      "provider" = {
        "server" = data.terraform_remote_state.vault.outputs.vault_url
        "caProvider" = {
          "name" = data.terraform_remote_state.vault.outputs.vault_client_tls_secret_name
          "key"  = "ca.crt"
          "type" = "Secret"
        }
        "tls" = {
          "certSecretRef" = {
            "name" = data.terraform_remote_state.vault.outputs.vault_client_tls_secret_name
            "key"  = "tls.crt"
          }
          "keySecretRef" = {
            "name" = data.terraform_remote_state.vault.outputs.vault_client_tls_secret_name
            "key"  = "tls.key"
          }
        }
        "auth" = {
          "kubernetes" = {
            "role" = data.terraform_remote_state.vault_config.outputs.generic_kubernetes_vault_auth_role_name
            "mountPath" = data.terraform_remote_state.vault_config.outputs.vault_kubernetes_path
          }
        }
      }
    }
  }
}

resource "kubernetes_manifest" "vault_pki_external_secret" {
  manifest = {
    "apiVersion" = "external-secrets.io/v1beta1"
    "kind" = "ExternalSecret"
    "metadata" = {
      "name" = local.vault_sso_generator_name
      "namespace" = local.namespace_sso
    }
    "spec" = {
      "refreshInterval" = "24h" # once a day
      "target" = {
        "name" = var.vault_database_sso_tls_secret_name
        "template" = {
          "type" = "kubernetes.io/tls"
          "metadata" = {
            "annotations" = {
              "replicator.v1.mittwald.de/replication-allowed" = "true"
              "replicator.v1.mittwald.de/replicate-to" = "${local.namespace_security}"
            }
          }
          "data" = {
            "tls.crt" = "{{ .certificate }}"
            "tls.key" = "{{ .private_key }}"
            "ca.crt"  = <<EOF
{{ $certArray := .ca_chain | fromJson}}
{{- range $certArray }}
{{ . }}
{{- end }}
            EOF
          }
        }
      }
      "dataFrom" = [{
        "sourceRef" = {
          "generatorRef" = {
            "apiVersion" = "generators.external-secrets.io/v1alpha1"
            "kind" = "VaultDynamicSecret"
            "name" = local.vault_sso_generator_name
          }
        }
      }]
    }
  }
}

resource "kubernetes_manifest" "vault_database_sso_static_role_generator" {
  manifest = {
    "apiVersion" = "generators.external-secrets.io/v1alpha1"
    "kind" = "VaultDynamicSecret"
    "metadata" = {
      "name" = local.vault_keycloak_database_name
      "namespace" = local.namespace_sso
    }
    "spec" = {
      "method" = "GET"
      "path" = data.terraform_remote_state.vault_config.outputs.vault_database_sso_keycloak_static_role_path
      "provider" = {
        "server" = data.terraform_remote_state.vault.outputs.vault_url
        "caProvider" = {
          "name" = data.terraform_remote_state.vault.outputs.vault_client_tls_secret_name
          "key"  = "ca.crt"
          "type" = "Secret"
        }
        "tls" = {
          "certSecretRef" = {
            "name" = data.terraform_remote_state.vault.outputs.vault_client_tls_secret_name
            "key"  = "tls.crt"
          }
          "keySecretRef" = {
            "name" = data.terraform_remote_state.vault.outputs.vault_client_tls_secret_name
            "key"  = "tls.key"
          }
        }
        "auth" = {
          "kubernetes" = {
            "role" = data.terraform_remote_state.vault_config.outputs.generic_kubernetes_vault_auth_role_name
            "mountPath" = data.terraform_remote_state.vault_config.outputs.vault_kubernetes_path
          }
        }
      }
    }
  }
}

resource "kubernetes_manifest" "keycloak_database_external_secret" {
  manifest = {
    "apiVersion" = "external-secrets.io/v1beta1"
    "kind" = "ExternalSecret"
    "metadata" = {
      "name" = local.vault_keycloak_database_name
      "namespace" = local.namespace_sso
    }
    "spec" = {
      "refreshInterval" = "20m" # every 20 minutes
      "target" = {
        "name" = var.vault_keycloak_database_secret_name
        "template" = {
          "type" = "Opaque"
          "metadata" = {}
          "data" = {
            "${local.database_sso_data_keys.database_key}" = "${local.database_sso_name}"
            "${local.database_sso_data_keys.user_key}" = "{{ .username }}"
            "${local.database_sso_data_keys.password_key}" = "{{ .password }}"
            "${local.database_sso_data_keys.host_key}" = format("%s.%s.svc.cluster.local", local.database_sso_service_name,local.namespace_sso)
            "${local.database_sso_data_keys.port_key}" = "${local.database_sso_port}"
          }
        }
      }
      "dataFrom" = [{
        "sourceRef" = {
          "generatorRef" = {
            "apiVersion" = "generators.external-secrets.io/v1alpha1"
            "kind" = "VaultDynamicSecret"
            "name" = local.vault_keycloak_database_name
          }
        }
      }]
    }
  }
}

resource "kubernetes_manifest" "vault_secret_store" {
  manifest = {
    "apiVersion" = "external-secrets.io/v1beta1"
    "kind" = "SecretStore"
    "metadata" = {
      "name" = local.vault_secret_store_name
      "namespace" = local.namespace_sso
    }
    "spec" = {
      "provider" = {
        "vault" = {
          "server" = data.terraform_remote_state.vault.outputs.vault_url
          "path" = data.terraform_remote_state.vault_config.outputs.vault_kv_2_path
          "version" = "v2"
          "caProvider" = {
            "name" = data.terraform_remote_state.vault.outputs.vault_client_tls_secret_name
            "key"  = "ca.crt"
            "type" = "Secret"
          }
          "tls" = {
            "certSecretRef" = {
              "name" = data.terraform_remote_state.vault.outputs.vault_client_tls_secret_name
              "key"  = "tls.crt"
            }
            "keySecretRef" = {
              "name" = data.terraform_remote_state.vault.outputs.vault_client_tls_secret_name
              "key"  = "tls.key"
            }
          }
          "auth" = {
            "kubernetes" = {
              "role" = data.terraform_remote_state.vault_config.outputs.generic_kubernetes_vault_auth_role_name
              "mountPath" = data.terraform_remote_state.vault_config.outputs.vault_kubernetes_path
            }
          }
        }
      }
    }
  }
}

resource "kubernetes_manifest" "keycloak_admin_secret" {
  manifest = {
    "apiVersion" = "external-secrets.io/v1beta1"
    "kind" = "ExternalSecret"
    "metadata" = {
      "name" = "keycloak-admin-user"
      "namespace" = local.namespace_sso
    }
    "spec" = {
      "refreshInterval" = "48h" # every 2 days
      "secretStoreRef" = {
        "name" = local.vault_secret_store_name
        "kind" = "SecretStore"
      }
      "target" = {
        "name" = var.vault_keycloak_admin_secret_name
        "template" = {
          "type" = "Opaque"
          "metadata" = {}
          "data" = {
            "admin-password" = "{{ .password }}"
          }
        }
      }
      "data" = [{
        "secretKey" = "password"
        "remoteRef" = {
          "key" = local.kv_keycloak_admin_cred
          "property" = "password"
        }
      }]
    }
  }
}
