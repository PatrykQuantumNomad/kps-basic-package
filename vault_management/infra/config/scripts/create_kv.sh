#!/usr/bin/env bash

# Bash safeties: exit on error, no unset variables, pipelines can't hide errors
set -o errexit -o nounset -o pipefail

# Configuration
PROJECT_ID="${project_id}"
REGION="${region}"
VAULT_ADDR="${vault_url}"

VAULT_TLS_CA_FILE="${certs_path}/ca.crt"
VAULT_TLS_CERT_FILE="${certs_path}/tls.crt"
VAULT_TLS_KEY_FILE="${certs_path}/tls.key"

# Curl options to be used with curl to Vault
curl_opts=("--location" "--silent" "--fail" "--cacert" "$${VAULT_TLS_CA_FILE}" "--cert" "$${VAULT_TLS_CERT_FILE}" "--key" "$${VAULT_TLS_KEY_FILE}")

PASSWORD_POLICY_NAME="${password_policy_name}"

log "Generating password for Keycloak admin user"
PASSWORD=$(generate_password "$${VAULT_TOKEN}" \
    "$${VAULT_ADDR}" "$${PASSWORD_POLICY_NAME}" "$${curl_opts[@]}") \
    || error_exit "Failed to generate password"
