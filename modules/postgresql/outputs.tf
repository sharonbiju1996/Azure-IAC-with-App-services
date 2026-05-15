output "postgresql_id" {
  value = azurerm_postgresql_flexible_server.this.id
}

output "postgresql_fqdn" {
  value = azurerm_postgresql_flexible_server.this.fqdn
}

output "postgresql_server_name" {
  value = azurerm_postgresql_flexible_server.this.name
}

output "database_ids" {
  value = {
    for k, v in azurerm_postgresql_flexible_server_database.this : k => v.id
  }
}
