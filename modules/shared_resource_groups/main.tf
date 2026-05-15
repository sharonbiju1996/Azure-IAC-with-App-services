locals {
  shared_resource_groups = {
    sentinel = {
      name      = "rg-shared-sentinel"
      lock_type = "CanNotDelete"
    }
    frontdoor = {
      name      = "rg-shared-frontdoor"
      lock_type = "CanNotDelete"
    }
  }

  common_tags = merge(var.tags, {
    environment = "shared"
    managed_by  = "terraform"
    tier        = "platform"
  })
}

resource "azurerm_resource_group" "this" {
  for_each = local.shared_resource_groups

  name     = each.value.name
  location = var.location
  tags = merge(local.common_tags, {
    service_tier = each.key
  })
}

resource "azurerm_management_lock" "this" {
  for_each = var.create_management_locks ? local.shared_resource_groups : {}

  name       = "lock-${each.value.name}"
  scope      = azurerm_resource_group.this[each.key].id
  lock_level = each.value.lock_type
  notes      = "Shared resource group protection"
}