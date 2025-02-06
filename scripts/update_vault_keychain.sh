#!/bin/bash
#
# update_vault_keychain.sh - Import vault-server-tls PEM files into macOS Keychain
#
# Description:
#   This script retrieves the "vault-server-tls" secret from the "kubert-security" namespace
#   and decodes the following keys from base64:
#     - tls.crt : The TLS certificate.
#     - tls.key : The TLS private key.
#     - ca.crt  : The CA certificate.
#
#   It then concatenates tls.crt and tls.key into a single PEM file and imports it into your
#   macOS login keychain so that you can use the client certificate to access
#       https://vault.kubert-security.svc
#
#   Additionally, it adds the CA certificate as a trusted root certificate.
#
# Requirements:
#   - kubectl: to fetch the secret.
#   - security: macOS command-line tool for keychain operations.
#   - base64:  to decode the secret data.
#
# Usage:
#   ./update_vault_keychain.sh
#
# Author: Your Name
# Date: YYYY-MM-DD
# ------------------------------------------------------------------------------

set -euo pipefail

# --- Configuration Variables ---
SECRET_NAME="vault-server-tls"
NAMESPACE="kubert-security"
WEBSITE_URL="https://vault.kubert-security.svc"
CLIENT_CERT_NAME="Vault TLS Certificate for vault.kubert-security.svc"

# --- Create a temporary working directory ---
TMP_DIR=$(mktemp -d)
CERT_FILE="$TMP_DIR/tls.crt"
KEY_FILE="$TMP_DIR/tls.key"
CLIENT_PEM_FILE="$TMP_DIR/client.pem"
CA_CERT_FILE="$TMP_DIR/ca.crt"

# Cleanup temporary files on exit
cleanup() {
    rm -rf "$TMP_DIR"
}
trap cleanup EXIT

# --- Retrieve and decode certificate files from the secret ---
echo "Fetching tls.crt from secret '$SECRET_NAME' in namespace '$NAMESPACE'..."
kubectl get secret "$SECRET_NAME" -n "$NAMESPACE" -o jsonpath="{.data.tls\.crt}" | base64 --decode > "$CERT_FILE"

echo "Fetching tls.key from secret '$SECRET_NAME' in namespace '$NAMESPACE'..."
kubectl get secret "$SECRET_NAME" -n "$NAMESPACE" -o jsonpath="{.data.tls\.key}" | base64 --decode > "$KEY_FILE"

echo "Fetching ca.crt from secret '$SECRET_NAME' in namespace '$NAMESPACE'..."
kubectl get secret "$SECRET_NAME" -n "$NAMESPACE" -o jsonpath="{.data.ca\.crt}" | base64 --decode > "$CA_CERT_FILE"

# --- Create a combined PEM file for client certificate and private key ---
#
# The PEM file is created by concatenating the certificate and its corresponding private key.
# This combined file can then be imported directly into the macOS keychain.
echo "Combining tls.crt and tls.key into a single PEM file..."
cat "$CERT_FILE" "$KEY_FILE" > "$CLIENT_PEM_FILE"

# --- Import the combined client PEM file into the macOS keychain ---
#
# The "security import" command can accept a PEM file containing both the certificate and the key.
echo "Importing client certificate (and key) into the macOS keychain..."
security import "$CLIENT_PEM_FILE" -k ~/Library/Keychains/login.keychain -A

# --- Add the CA certificate as a trusted certificate ---
echo "Adding CA certificate to the trusted store..."
security add-trusted-cert -d -r trustRoot -k ~/Library/Keychains/login.keychain "$CA_CERT_FILE"

echo "Certificates have been successfully imported into your keychain."
echo "You can now access your website at ${WEBSITE_URL}"
