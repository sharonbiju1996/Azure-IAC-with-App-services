output "apim_id" {
  value = azurerm_api_management.this.id
}

output "apim_name" {
  value = azurerm_api_management.this.name
}

output "apim_gateway_url" {
  description = "Primary gateway URL (internal DNS name inside the VNet)."
  value       = azurerm_api_management.this.gateway_url
}

output "apim_private_ip" {
  description = "First private IP of the APIM gateway (inside the VNet subnet)."
  value       = try(azurerm_api_management.this.private_ip_addresses[0], null)
}

output "apim_principal_id" {
  description = "System-assigned managed identity principal ID. Use for RBAC grants (e.g. Key Vault Secrets User for named-value secret references). Null when enable_managed_identity = false."
  value = try(
    azurerm_api_management.this.identity[0].principal_id,
    null
  )
}

output "api_ids" {
  description = "Map of service key -> APIM API resource ID."
  value = {
    for k, v in azurerm_api_management_api.this : k => v.id
  }
}
