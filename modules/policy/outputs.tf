output "policy_assignment_ids" {
  description = "Map of '<policy_slug>--<rg_name>' -> assignment resource ID."
  value = {
    for k, v in azurerm_resource_group_policy_assignment.this : k => v.id
  }
}
