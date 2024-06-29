# Allow access to KV
path "${vault_mount.kv_v2.path}/*" {
  capabilities = ["read", "create", "update"]
}

# Access to metrics endpoint
path "sys/metrics" {
  capabilities = ["read"]
}

# Access to Root PKI issuer
path "${vault_mount.pki.path}/*" {
  capabilities = ["read","list"]
}

# Access to Intermediate PKI issuer
path "${vault_mount.pki_intermediate_databases.path}/*" {
  capabilities = ["read","update","create","list"]
}

%{ if configure_sso_database }
# Rotate DB root password
path "${vault_mount.database.path}/rotate-root/*" {
  capabilities = ["read", "update"]
}

# Get static database role
path "${vault_mount.database.path}/static-creds/*" {
  capabilities = ["read", "update"]
}
%{ endif }

# Read password policy
path "sys/policies/password/*" {
  capabilities = ["read"]
}

# Access to metrics endpoint
path "sys/metrics" {
  capabilities = ["read", "list"]
}

# Access to mount endpoint
path "sys/mounts" {
  capabilities = ["read", "list"]
}
