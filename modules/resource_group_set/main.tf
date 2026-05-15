

resource "azurerm_resource_group" "this" {
  for_each = local.rg_definitions

  name     = each.value.name
  location = var.location
  tags = merge(local.common_tags, {
    service_tier = each.key
  })
}

resource "azurerm_management_lock" "this" {
  for_each = {
    for k, v in local.rg_definitions : k => v
    if v.lock_type != null
  }

  name       = "lock-${each.value.name}"
  scope      = azurerm_resource_group.this[each.key].id
  lock_level = each.value.lock_type
  notes      = "Applied from architecture proposal"
}