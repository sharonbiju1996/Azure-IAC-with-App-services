output "acr_id" {
  description = "Resource ID of the ACR"
  value       = azurerm_container_registry.this.id
}

output "login_server" {
  description = "Login server URL of the ACR"
  value       = azurerm_container_registry.this.login_server
}

output "name" {
  description = "Name of the ACR"
  value       = azurerm_container_registry.this.name
}
