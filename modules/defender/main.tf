data "azurerm_client_config" "current" {}

# =============================================================================
# Defender for Cloud plans — enable Standard tier for each resource type.
# One azurerm_security_center_subscription_pricing per plan (for_each over
# the map in locals so adding a new plan is a single-line edit).
# =============================================================================
resource "azurerm_security_center_subscription_pricing" "this" {
  for_each = local.defender_plans

  tier          = each.value.tier
  resource_type = each.key
  subplan       = each.value.subplan
}

# =============================================================================
# Security contact — single email for alert + admin notifications.
# Resource name must be "default" (Azure enforces a singleton).
# =============================================================================
resource "azurerm_security_center_contact" "this" {
  name                = "default"
  email               = var.security_contact_email
  alert_notifications = true
  alerts_to_admins    = true
}

# =============================================================================
# Default workspace — where the MMA agent ships its Defender data.
# =============================================================================
resource "azurerm_security_center_workspace" "this" {
  scope        = local.subscription_scope
  workspace_id = var.log_analytics_workspace_id

  depends_on = [azurerm_security_center_subscription_pricing.this]
}

# =============================================================================
# Integrations backing vulnerability-assessment data sources.
# - MCAS  → Cloud App Security signal ingestion
# - WDATP → Microsoft Defender for Endpoint (TVM / VA for servers)
# =============================================================================
resource "azurerm_security_center_setting" "mcas" {
  setting_name = "MCAS"
  enabled      = true
}

resource "azurerm_security_center_setting" "wdatp" {
  setting_name = "WDATP"
  enabled      = true
}

# =============================================================================
# Continuous export → Log Analytics. One automation resource, three sources:
# security alerts, recommendations (Assessments), and secure-score snapshots.
# No rule_set = export everything for each source.
# =============================================================================
resource "azurerm_security_center_automation" "export" {
  name                = "export-defender-to-law"
  resource_group_name = var.resource_group_name
  location            = var.location

  scopes = [local.subscription_scope]

  action {
    type        = "loganalytics"
    resource_id = var.log_analytics_workspace_id
  }

  source {
    event_source = "Alerts"
  }

  source {
    event_source = "Assessments"
  }

  source {
    event_source = "SecureScores"
  }

  tags = local.common_tags

  depends_on = [azurerm_security_center_subscription_pricing.this]
}
