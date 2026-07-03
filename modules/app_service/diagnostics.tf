resource "azurerm_monitor_diagnostic_setting" "this" {
  for_each = local.services

  name                       = "diag-${each.key}"
  target_resource_id         = azurerm_linux_web_app.this[each.key].id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category = "AppServiceHTTPLogs"
  }

  enabled_log {
    category = "AppServiceAppLogs"
  }

  enabled_log {
    category = "AppServiceConsoleLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}
