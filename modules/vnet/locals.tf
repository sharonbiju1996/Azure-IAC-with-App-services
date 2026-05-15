locals {
  common_tags = merge(var.tags, {
    managed_by = "terraform"
    module     = "vnet"
  })

  subnet_nsg_links = {
    for k, v in var.subnets : k => v
    if try(v.nsg_name, null) != null
  }

  subnet_route_table_links = {
    for k, v in var.subnets : k => v
    if try(v.route_table_name, null) != null
  }

  nsg_rules = flatten([
    for nsg_key, nsg in var.network_security_groups : [
      for rule in try(nsg.security_rules, []) : {
        nsg_key                    = nsg_key
        name                       = rule.name
        priority                   = rule.priority
        direction                  = rule.direction
        access                     = rule.access
        protocol                   = rule.protocol
        source_port_range          = rule.source_port_range
        destination_port_range     = rule.destination_port_range
        source_address_prefix      = rule.source_address_prefix
        destination_address_prefix = rule.destination_address_prefix
      }
    ]
  ])

  nsg_rules_map = {
    for rule in local.nsg_rules :
    "${rule.nsg_key}-${rule.name}" => rule
  }

  route_entries = flatten([
    for rt_key, rt in var.route_tables : [
      for route in try(rt.routes, []) : {
        rt_key                 = rt_key
        name                   = route.name
        address_prefix         = route.address_prefix
        next_hop_type          = route.next_hop_type
        next_hop_in_ip_address = try(route.next_hop_in_ip_address, null)
      }
    ]
  ])

  route_entries_map = {
    for route in local.route_entries :
    "${route.rt_key}-${route.name}" => route
  }
}