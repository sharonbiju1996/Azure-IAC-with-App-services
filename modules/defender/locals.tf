locals {
  common_tags = merge(var.tags, {
    managed_by = "terraform"
    module     = "defender"
  })

  subscription_id    = data.azurerm_client_config.current.subscription_id
  subscription_scope = "/subscriptions/${local.subscription_id}"

  # All Defender for Cloud plans we enable at Standard tier. resource_type
  # strings here map 1:1 to azurerm_security_center_subscription_pricing.
  # subplan is required for plans that have one (else Azure picks a default
  # and Terraform sees drift forcing replacement); null for plans without.
  defender_plans = {
    VirtualMachines               = { tier = "Standard", subplan = "P2" }
    SqlServers                    = { tier = "Standard", subplan = null }
    AppServices                   = { tier = "Standard", subplan = null }
    StorageAccounts               = { tier = "Standard", subplan = "DefenderForStorageV2" }
    KeyVaults                     = { tier = "Standard", subplan = "PerKeyVault" }
    Arm                           = { tier = "Standard", subplan = "PerSubscription" }
    Dns                           = { tier = "Standard", subplan = null }
    ContainerRegistry             = { tier = "Standard", subplan = null }
    OpenSourceRelationalDatabases = { tier = "Standard", subplan = null }
  }
}
