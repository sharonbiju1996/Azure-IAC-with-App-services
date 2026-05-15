data "azurerm_client_config" "current" {}

# =============================================================================
# Resource-group-scoped policy assignments.
# One resource, for_each over the (policy × rg) cross-product map in locals.
# Assignment name is just the policy slug — names only need to be unique
# within the RG scope, so the same slug is reused across the 5 RGs.
# =============================================================================
resource "azurerm_resource_group_policy_assignment" "this" {
  for_each = local.assignments

  name                 = each.value.policy_key
  resource_group_id    = each.value.rg_id
  policy_definition_id = each.value.policy.definition_id
  display_name         = each.value.policy.display_name
  description          = each.value.policy.display_name
  parameters           = jsonencode(each.value.policy.parameters)
}
