output "defender_pricing_tier_ids" {
  description = "Map of resource_type -> pricing resource ID for each enabled Defender plan."
  value = {
    for k, v in azurerm_security_center_subscription_pricing.this : k => v.id
  }
}
