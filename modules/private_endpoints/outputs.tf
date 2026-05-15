output "private_endpoint_ids" {
  description = "Map of service key -> private endpoint resource ID."
  value = {
    for k, v in azurerm_private_endpoint.this : k => v.id
  }
}

output "private_endpoint_ips" {
  description = "Map of service key -> private IP address assigned to the endpoint NIC."
  value = {
    for k, v in azurerm_private_endpoint.this :
    k => v.private_service_connection[0].private_ip_address
  }
}

output "private_dns_zone_ids" {
  description = "Map of DNS zone key -> private DNS zone resource ID."
  value = {
    for k, v in azurerm_private_dns_zone.this : k => v.id
  }
}
