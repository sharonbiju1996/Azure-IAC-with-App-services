output "frontdoor_id" {
  value = azurerm_cdn_frontdoor_profile.this.id
}

output "frontdoor_endpoint_hostname" {
  description = "Default FD hostname (e.g. afd-emr-dev-001.z01.azurefd.net). Use as CNAME target for custom domains."
  value       = azurerm_cdn_frontdoor_endpoint.this.host_name
}

output "frontdoor_principal_id" {
  description = "System-assigned MI principal ID. Already granted Key Vault Secrets User."
  value       = azurerm_cdn_frontdoor_profile.this.identity[0].principal_id
}

output "waf_policy_id" {
  value = azurerm_cdn_frontdoor_firewall_policy.this.id
}

output "endpoint_id" {
  value = azurerm_cdn_frontdoor_endpoint.this.id
}

output "custom_domain_id" {
  value = one(azurerm_cdn_frontdoor_custom_domain.wildcard[*].id)
}

output "cname_value" {
  description = "Point a CNAME record for *.myh.com to this hostname."
  value       = azurerm_cdn_frontdoor_endpoint.this.host_name
}

output "domain_validation_token" {
  description = "Add a TXT record: _dnsauth.myh.com → this value to prove domain ownership."
  value       = one(azurerm_cdn_frontdoor_custom_domain.wildcard[*].validation_token)
}
