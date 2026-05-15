resource "azurerm_private_dns_zone" "this" {
  count = var.delegated_subnet_id != null ? 1 : 0

  name                = "privatelink.postgres.database.azure.com"
  resource_group_name = var.resource_group_name
  tags                = local.common_tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "this" {
  count = var.delegated_subnet_id != null ? 1 : 0

  name                  = "link-${var.name}"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.this[0].name
  virtual_network_id    = var.vnet_id
  registration_enabled  = false
  tags                  = local.common_tags
}

resource "azurerm_postgresql_flexible_server" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name

  version    = var.postgresql_version
  sku_name   = var.sku_name
  storage_mb = var.storage_mb

  delegated_subnet_id           = var.delegated_subnet_id
  private_dns_zone_id           = var.delegated_subnet_id != null ? azurerm_private_dns_zone.this[0].id : null
  public_network_access_enabled = var.public_network_access_enabled

  administrator_login    = var.admin_username
  administrator_password = var.admin_password

  zone                         = "1"
  backup_retention_days        = var.backup_retention_days
  geo_redundant_backup_enabled = var.geo_redundant_backup_enabled

  authentication {
    password_auth_enabled = true
  }

  dynamic "high_availability" {
    for_each = var.high_availability_enabled ? [1] : []
    content {
      mode = var.ha_mode
      # SameZone places the standby in the same AZ as the primary; ZoneRedundant
      # spreads across two AZs. Standby zone must equal primary zone in SameZone.
      standby_availability_zone = var.ha_mode == "SameZone" ? "1" : "2"
    }
  }

  tags = local.common_tags

  depends_on = [azurerm_private_dns_zone_virtual_network_link.this]
}

resource "azurerm_postgresql_flexible_server_database" "this" {
  for_each = local.databases

  name      = each.value
  server_id = azurerm_postgresql_flexible_server.this.id
  charset   = "UTF8"
  collation = "en_US.utf8"
}
