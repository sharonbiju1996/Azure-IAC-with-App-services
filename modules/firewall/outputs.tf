output "firewall_id" {
  value = azurerm_firewall.this.id
}

output "firewall_name" {
  value = azurerm_firewall.this.name
}

output "firewall_private_ip" {
  value = azurerm_firewall.this.ip_configuration[0].private_ip_address
}

output "firewall_public_ip" {
  value = azurerm_public_ip.this.ip_address
}

output "public_ip_id" {
  value = azurerm_public_ip.this.id
}
