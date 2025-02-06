#!/bin/bash
#
# check_cert.sh - Check TLS certificate expiry dates in a Kubernetes secret.
#
# Description:
#   This script retrieves TLS certificate data from a specified Kubernetes secret,
#   decodes the certificates, and prints their expiry dates using OpenSSL.
#   It checks for both "tls.crt" and "ca.crt" keys by default.
#
#   If OpenSSL returns an error such as:
#     Failed certificate data (unverified): subject "...", serial number ..., issuer "..."
#   the script will detect it and print a warning with the full error details.
#
# Usage:
#   ./check_cert.sh <secret-name> [namespace]
#
#   <secret-name> : The name of the Kubernetes secret containing the TLS certificates.
#   [namespace]   : (Optional) The Kubernetes namespace where the secret exists.
#                   Defaults to "default" if not provided.
#
# Requirements:
#   - kubectl: To interact with the Kubernetes API.
#   - openssl: To parse the certificate and extract the expiry date.
#   - base64:  To decode base64-encoded certificate data.
#   - tput:    To output ANSI color codes.
#
# Example:
#   ./check_cert.sh database-sso-tls kubert-sso
#
# Exit Codes:
#   0 - Success.
#   1 - Missing arguments or required commands.
#   2 - Error retrieving certificate data.
#
# Author: Your Name
# Date: YYYY-MM-DD
# ------------------------------------------------------------------------------

# Enable strict error handling
set -euo pipefail

# Define color variables using tput
BLUE=$(tput setaf 4)
GREEN=$(tput setaf 2)
RED=$(tput setaf 1)
YELLOW=$(tput setaf 3)
RESET=$(tput sgr0)

# Function to output error messages in red
error() {
  echo "${RED}ERROR: $*${RESET}" >&2
}

# Verify that required commands are available
for cmd in kubectl openssl base64 tput; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    error "Required command '$cmd' is not installed. Please install it and try again."
    exit 1
  fi
done

# Determine the appropriate flag for base64 decoding based on the OS
BASE64_DECODE_FLAG="--decode"
if [[ "$(uname)" == "Darwin" ]]; then
  BASE64_DECODE_FLAG="-D"
fi

# Check for required arguments
if [ "$#" -lt 1 ]; then
  error "Usage: $0 <secret-name> [namespace]"
  exit 1
fi

# Set variables for secret name and namespace (default to "default" if not provided)
SECRET_NAME="$1"
NAMESPACE="${2:-default}"

# Header output
echo -e "\n${YELLOW}Checking TLS certificates for secret '${SECRET_NAME}' in namespace '${NAMESPACE}'${RESET}"

# Define the certificate keys to check
certificates=("tls.crt" "ca.crt")

# Loop over each certificate type
for cert in "${certificates[@]}"; do
  # Escape the dot in the key name (e.g., "tls.crt" becomes "tls\.crt")
  key=$(echo "$cert" | sed 's/\./\\./')

  # Print the certificate name in blue
  printf "\n${BLUE}Certificate: %s${RESET}\n" "$cert"

  # Retrieve the base64-encoded certificate data from the Kubernetes secret
  certdata=$(kubectl get secret "$SECRET_NAME" -n "$NAMESPACE" -o jsonpath="{.data.$key}" 2>/dev/null || true)

  if [ -z "$certdata" ]; then
    echo -e "  ${RED}Could not retrieve certificate data for '$cert'. Skipping...${RESET}"
    continue
  fi

  # Decode the certificate data
  decoded=$(echo "$certdata" | base64 $BASE64_DECODE_FLAG)

  # Extract the expiry date using OpenSSL, capturing any errors
  expiry_output=$(echo "$decoded" | openssl x509 -noout -enddate 2>&1 || true)

  if echo "$expiry_output" | grep -q "Failed certificate data (unverified)"; then
    echo -e "  ${YELLOW}WARNING: Unverified certificate data detected:${RESET}"
    echo -e "  ${YELLOW}$expiry_output${RESET}"
  elif [ -z "$expiry_output" ]; then
    echo -e "  ${RED}Could not retrieve expiry date for '$cert'.${RESET}"
  else
    printf "  Expiry: ${GREEN}%s${RESET}\n" "$expiry_output"
  fi
done

exit 0
