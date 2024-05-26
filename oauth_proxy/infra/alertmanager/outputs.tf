/*
 * Outputs for Oauth Proxy deployment.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

output "oauth2_proxy_cookie_name" {
  value       = var.cookie_name
  description = "OAuth2 Proxy cookie name"
}

output "oauth2_proxy_url_prefix" {
  value       = var.oauth2_url_prefix
  description = "OAuth2 Proxy URL prefix used to access the proxy."
}
