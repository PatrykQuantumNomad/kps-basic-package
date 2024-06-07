/*
 * Outputs for Oauth Proxy deployment.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

output "oauth2_proxy_cookie_name_oc" {
  value       = var.cookie_name
  description = "OpenCost OAuth2 Proxy cookie name"
}

output "oauth2_proxy_url_prefix_oc" {
  value       = var.oauth2_url_prefix_oc
  description = "OpenCost OAuth2 Proxy URL prefix used to access proxy."
}
