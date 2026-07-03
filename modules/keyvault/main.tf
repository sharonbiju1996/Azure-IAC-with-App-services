resource "azurerm_key_vault" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  tenant_id           = var.tenant_id
  sku_name            = "standard"

  rbac_authorization_enabled    = true
  purge_protection_enabled      = true
  soft_delete_retention_days    = 90
  public_network_access_enabled = var.public_network_access_enabled

  lifecycle {
    ignore_changes = [network_acls]
  }

  network_acls {
    default_action             = "Deny"
    bypass                     = "AzureServices"
    virtual_network_subnet_ids = var.vnet_integration_subnet_id != null ? [var.vnet_integration_subnet_id] : []
    ip_rules                   = var.allowed_ip_ranges
  }

  tags = local.common_tags
}

resource "azurerm_role_assignment" "devops_secrets_officer" {
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = var.devops_principal_object_id
}

# Prevent Terraform from removing manually added IPs
# IPs are managed manually via portal/CLI
