# ---------------------------------------------------------------------------
# Monitoring — consume these in per-env workspaces via remote state or
# manual tfvars plumbing.
# ---------------------------------------------------------------------------
output "law_id" {
  value = module.platform_monitoring.law_id
}

output "law_workspace_id" {
  value = module.platform_monitoring.law_workspace_id
}

output "app_insights_id" {
  value = module.platform_monitoring.app_insights_id
}

output "app_insights_connection_string" {
  description = "Paste this into each env's tfvars as app_insights_connection_string."
  value       = module.platform_monitoring.app_insights_connection_string
  sensitive   = true
}

output "instrumentation_key" {
  value     = module.platform_monitoring.instrumentation_key
  sensitive = true
}

# ---------------------------------------------------------------------------
# APIM
# ---------------------------------------------------------------------------
output "apim_id" {
  value = module.platform_apim.apim_id
}

output "apim_gateway_url" {
  value = module.platform_apim.apim_gateway_url
}

output "apim_principal_id" {
  value = module.platform_apim.apim_principal_id
}

# ---------------------------------------------------------------------------
# Front Door (conditional — only present if KV + storage + APIM wired)
# ---------------------------------------------------------------------------
output "frontdoor_id" {
  value = one(module.platform_frontdoor[*].frontdoor_id)
}

output "frontdoor_endpoint_hostname" {
  value = one(module.platform_frontdoor[*].frontdoor_endpoint_hostname)
}

output "cname_value" {
  description = "Point CNAME for *.myh.com to this hostname."
  value       = one(module.platform_frontdoor[*].cname_value)
}

# ---------------------------------------------------------------------------
# Defender
# ---------------------------------------------------------------------------
output "defender_pricing_tier_ids" {
  value = module.platform_defender.defender_pricing_tier_ids
}
