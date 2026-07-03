output "zone_id" {
  value = azurerm_dns_zone.this.id
}

output "zone_name" {
  value = azurerm_dns_zone.this.name
}

output "name_servers" {
  description = "Name servers to configure in HostingRaja"
  value       = azurerm_dns_zone.this.name_servers
}

