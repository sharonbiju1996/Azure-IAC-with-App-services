resource "azurerm_public_ip" "this" {
  name                = "pip-${var.name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.common_tags
}

# Basic SKU requires a separate management public IP attached to the
# AzureFirewallManagementSubnet. Created only when sku_tier = "Basic".
resource "azurerm_public_ip" "mgmt" {
  count = var.sku_tier == "Basic" ? 1 : 0

  name                = "pip-${var.name}-mgmt"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.common_tags
}

resource "azurerm_firewall" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku_name            = "AZFW_VNet"
  sku_tier            = var.sku_tier
  tags                = local.common_tags

  ip_configuration {
    name                 = "ipconfig1"
    subnet_id            = var.subnet_id
    public_ip_address_id = azurerm_public_ip.this.id
  }

  dynamic "management_ip_configuration" {
    for_each = var.sku_tier == "Basic" ? [1] : []
    content {
      name                 = "mgmtipconfig"
      subnet_id            = var.management_subnet_id
      public_ip_address_id = azurerm_public_ip.mgmt[0].id
    }
  }

  lifecycle {
    postcondition {
      condition = (
        var.expected_private_ip == null ||
        self.ip_configuration[0].private_ip_address == var.expected_private_ip
      )
      error_message = "Azure Firewall private IP '${self.ip_configuration[0].private_ip_address}' does not match expected '${var.expected_private_ip}'. Route tables that depend on this IP will be broken."
    }
  }
}
