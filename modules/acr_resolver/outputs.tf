output "acr_id" {
  value = var.create_acr ? azurerm_container_registry.this[0].id : data.azurerm_container_registry.existing[0].id
}
output "login_server" {
  value = var.create_acr ? azurerm_container_registry.this[0].login_server : data.azurerm_container_registry.existing[0].login_server
}
output "name" {
  value = var.create_acr ? azurerm_container_registry.this[0].name : data.azurerm_container_registry.existing[0].name
}
