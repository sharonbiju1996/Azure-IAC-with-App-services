# =============================================================================
# Log Analytics Workspace
# =============================================================================
resource "azurerm_log_analytics_workspace" "this" {
  name                = var.log_analytics_workspace_name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = var.log_retention_in_days

  tags = local.common_tags
}

# =============================================================================
# Application Insights (workspace-based)
# =============================================================================
resource "azurerm_application_insights" "this" {
  name                = var.app_insights_name
  location            = var.location
  resource_group_name = var.resource_group_name
  workspace_id        = azurerm_log_analytics_workspace.this.id
  application_type    = "web"

  tags = local.common_tags
}

# =============================================================================
# Action Group — single group for all alerts
# =============================================================================
resource "azurerm_monitor_action_group" "this" {
  name                = "ag-${replace(var.app_insights_name, "appi-", "")}-alerts"
  resource_group_name = var.resource_group_name
  short_name          = "emr-alerts"

  email_receiver {
    name          = "platform-team"
    email_address = var.alert_email
  }

  tags = local.common_tags
}

# =============================================================================
# Diagnostic Settings — each resource is wired only if its ID was provided.
# Workspaces without a given service (e.g. shared workspace has no PostgreSQL)
# pass null and skip the corresponding setting.
# =============================================================================

resource "azurerm_monitor_diagnostic_setting" "firewall" {
  for_each                   = var.firewall_id != null ? { "firewall" = var.firewall_id } : {}
  name                       = "firewall-to-law"
  target_resource_id         = each.value
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_diagnostic_setting" "keyvault" {
  for_each                   = var.keyvault_id != null ? { "keyvault" = var.keyvault_id } : {}
  name                       = "keyvault-to-law"
  target_resource_id         = each.value
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_diagnostic_setting" "servicebus" {
  for_each                   = var.servicebus_id != null ? { "servicebus" = var.servicebus_id } : {}
  name                       = "servicebus-to-law"
  target_resource_id         = each.value
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_diagnostic_setting" "postgresql" {
  for_each                   = var.postgresql_id != null ? { "postgresql" = var.postgresql_id } : {}
  name                       = "postgresql-to-law"
  target_resource_id         = each.value
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_diagnostic_setting" "redis" {
  for_each                   = var.redis_id != null ? { "redis" = var.redis_id } : {}
  name                       = "redis-to-law"
  target_resource_id         = each.value
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_diagnostic_setting" "storage" {
  for_each                   = var.storage_account_id != null ? { "storage" = var.storage_account_id } : {}
  name                       = "storage-to-law"
  target_resource_id         = each.value
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_diagnostic_setting" "storage_blob" {
  for_each                   = var.storage_account_id != null ? { "blob" = "${var.storage_account_id}/blobServices/default" } : {}
  name                       = "storage-blob-to-law"
  target_resource_id         = each.value
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

# =============================================================================
# Metric Alerts — each alert is gated on the existence of its target.
# =============================================================================

# --- App Service ---

resource "azurerm_monitor_metric_alert" "app_service_cpu" {
  count               = var.app_service_plan_id != null ? 1 : 0
  name                = "alert-app-service-cpu"
  resource_group_name = var.resource_group_name
  scopes              = [var.app_service_plan_id]
  description         = "App Service Plan CPU > 80% for 5 minutes."
  severity            = 2
  frequency           = "PT1M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.Web/serverfarms"
    metric_name      = "CpuPercentage"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
  }

  action {
    action_group_id = azurerm_monitor_action_group.this.id
  }

  tags = local.common_tags
}

resource "azurerm_monitor_metric_alert" "app_service_http_5xx" {
  count               = var.app_service_plan_id != null ? 1 : 0
  name                = "alert-app-service-http-5xx"
  resource_group_name = var.resource_group_name
  scopes              = [var.app_service_plan_id]
  description         = "App Service HTTP 5xx errors > 10 per minute."
  severity            = 2
  frequency           = "PT1M"
  window_size         = "PT1M"

  criteria {
    metric_namespace = "Microsoft.Web/serverfarms"
    metric_name      = "HttpQueueLength"
    aggregation      = "Total"
    operator         = "GreaterThan"
    threshold        = 10
  }

  action {
    action_group_id = azurerm_monitor_action_group.this.id
  }

  tags = local.common_tags
}

# --- PostgreSQL ---

resource "azurerm_monitor_metric_alert" "postgresql_cpu" {
  count               = var.postgresql_id != null ? 1 : 0
  name                = "alert-postgresql-cpu"
  resource_group_name = var.resource_group_name
  scopes              = [var.postgresql_id]
  description         = "PostgreSQL CPU > 80%."
  severity            = 2
  frequency           = "PT1M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.DBforPostgreSQL/flexibleServers"
    metric_name      = "cpu_percent"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
  }

  action {
    action_group_id = azurerm_monitor_action_group.this.id
  }

  tags = local.common_tags
}

resource "azurerm_monitor_metric_alert" "postgresql_storage" {
  count               = var.postgresql_id != null ? 1 : 0
  name                = "alert-postgresql-storage"
  resource_group_name = var.resource_group_name
  scopes              = [var.postgresql_id]
  description         = "PostgreSQL storage usage > 80%."
  severity            = 2
  frequency           = "PT5M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.DBforPostgreSQL/flexibleServers"
    metric_name      = "storage_percent"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
  }

  action {
    action_group_id = azurerm_monitor_action_group.this.id
  }

  tags = local.common_tags
}

# --- Redis ---

resource "azurerm_monitor_metric_alert" "redis_cpu" {
  count               = var.redis_id != null ? 1 : 0
  name                = "alert-redis-cpu"
  resource_group_name = var.resource_group_name
  scopes              = [var.redis_id]
  description         = "Redis CPU > 80%."
  severity            = 2
  frequency           = "PT1M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.Cache/redis"
    metric_name      = "percentProcessorTime"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
  }

  action {
    action_group_id = azurerm_monitor_action_group.this.id
  }

  tags = local.common_tags
}

resource "azurerm_monitor_metric_alert" "redis_memory" {
  count               = var.redis_id != null ? 1 : 0
  name                = "alert-redis-memory"
  resource_group_name = var.resource_group_name
  scopes              = [var.redis_id]
  description         = "Redis memory usage > 80%."
  severity            = 2
  frequency           = "PT1M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.Cache/redis"
    metric_name      = "usedmemorypercentage"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
  }

  action {
    action_group_id = azurerm_monitor_action_group.this.id
  }

  tags = local.common_tags
}

# --- Service Bus ---

resource "azurerm_monitor_metric_alert" "servicebus_dlq" {
  count               = var.servicebus_id != null ? 1 : 0
  name                = "alert-servicebus-dlq"
  resource_group_name = var.resource_group_name
  scopes              = [var.servicebus_id]
  description         = "Service Bus dead-lettered messages > 0."
  severity            = 2
  frequency           = "PT1M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.ServiceBus/namespaces"
    metric_name      = "DeadletteredMessages"
    aggregation      = "Total"
    operator         = "GreaterThan"
    threshold        = 0
  }

  action {
    action_group_id = azurerm_monitor_action_group.this.id
  }

  tags = local.common_tags
}

# --- Key Vault ---

resource "azurerm_monitor_metric_alert" "keyvault_availability" {
  count               = var.keyvault_id != null ? 1 : 0
  name                = "alert-keyvault-availability"
  resource_group_name = var.resource_group_name
  scopes              = [var.keyvault_id]
  description         = "Key Vault availability dropped below 100%."
  severity            = 1
  frequency           = "PT1M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.KeyVault/vaults"
    metric_name      = "Availability"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = 100
  }

  action {
    action_group_id = azurerm_monitor_action_group.this.id
  }

  tags = local.common_tags
}

# --- Front Door ---

resource "azurerm_monitor_metric_alert" "frontdoor_4xx" {
  count               = var.frontdoor_alerts_enabled ? 1 : 0
  name                = "alert-frontdoor-4xx"
  resource_group_name = var.resource_group_name
  scopes              = [var.frontdoor_id]
  description         = "Front Door 4xx errors > 50 per minute."
  severity            = 3
  frequency           = "PT1M"
  window_size         = "PT1M"

  criteria {
    metric_namespace = "Microsoft.Cdn/profiles"
    metric_name      = "Percentage4XX"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 5
  }

  action {
    action_group_id = azurerm_monitor_action_group.this.id
  }

  tags = local.common_tags
}

resource "azurerm_monitor_metric_alert" "frontdoor_5xx" {
  count               = var.frontdoor_alerts_enabled ? 1 : 0
  name                = "alert-frontdoor-5xx"
  resource_group_name = var.resource_group_name
  scopes              = [var.frontdoor_id]
  description         = "Front Door 5xx errors > 10 per minute."
  severity            = 2
  frequency           = "PT1M"
  window_size         = "PT1M"

  criteria {
    metric_namespace = "Microsoft.Cdn/profiles"
    metric_name      = "Percentage5XX"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 1
  }

  action {
    action_group_id = azurerm_monitor_action_group.this.id
  }

  tags = local.common_tags
}
