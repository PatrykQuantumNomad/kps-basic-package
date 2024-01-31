# Allow managing leases
path "sys/leases/*"
{
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}
# Manage auth methods broadly across Vault
path "auth/*"
{
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}
# Create, update, and delete auth methods
path "sys/auth/*"
{
  capabilities = ["create", "update", "delete", "sudo"]
}
# List auth methods
path "sys/auth"
{
  capabilities = ["read"]
}
# Allow creating tokens
path "auth/token/create" {
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}
# List existing policies
path "sys/policies/acl"
{
  capabilities = ["read","list"]
}
# Create and manage ACL policies
path "sys/policies/acl/*"
{
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}
# process policies
path "sys/policies/password/*"
{
  capabilities = ["create", "read", "update", "delete", "list"]
}
# List, create, update, and delete key/value secrets
path "secret/*"
{
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}
# Manage secret engines
path "sys/mounts/*"
{
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}
path "sys/remount/*"
{
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}
path "sys/mounts"
{
  capabilities = ["read","update", "sudo"]
}
path "sys/remount"
{
  capabilities = ["read","update", "sudo"]
}
# Read health checks
path "sys/health"
{
  capabilities = ["read", "sudo"]
}
# Configure the database secrets engine and create roles
path "database/*" {
  capabilities = [ "create", "read", "update", "delete", "list" ]
}
# pki secrets engine
path "pki*" {
  capabilities = [ "create", "read", "update", "delete", "list", "sudo" ]
}
# sudo capability is required to manage audit devices
path "sys/audit/*"
{
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}
# To list enabled audit devices, sudo capability is required
path "sys/audit"
{
  capabilities = ["read", "sudo"]
}
# key/value secrets version 2
path "kv*" {
  capabilities = [ "create", "read", "update", "delete", "list"]
}
# GCP secrets
path "gcp*" {
  capabilities = [ "create", "read", "update", "delete", "list"]
}
