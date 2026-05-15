resource "azurerm_service_plan" "this" {
  name                = var.app_service_plan_name
  location            = var.location
  resource_group_name = var.resource_group_name
  os_type             = "Linux"
  sku_name            = var.sku_name

  tags = local.common_tags
}

resource "azurerm_linux_web_app" "this" {
  for_each = local.services

  name                = "${var.app_service_name_prefix}-${each.key}"
  location            = var.location
  resource_group_name = var.resource_group_name
  service_plan_id     = azurerm_service_plan.this.id

  https_only                = true
  virtual_network_subnet_id = var.vnet_integration_subnet_id

  identity {
    type = "SystemAssigned"
  }

  site_config {
    minimum_tls_version               = "1.2"
    always_on                         = true
    health_check_path                 = each.value.health_check_path
    health_check_eviction_time_in_min = 2
    vnet_route_all_enabled            = true
    app_command_line                  = try(local.service_overrides[each.key].app_command_line, null)

    application_stack {
      java_version        = each.value.runtime == "java" ? "21" : null
      java_server         = each.value.runtime == "java" ? "JAVA" : null
      java_server_version = each.value.runtime == "java" ? "21" : null
      python_version      = each.value.runtime == "python" ? "3.11" : null
    }

    ip_restriction {
      name       = "allow-apim"
      priority   = 100
      action     = "Allow"
      ip_address = var.apim_subnet_cidr
    }

    ip_restriction {
      name       = "allow-vnet-integration"
      priority   = 200
      action     = "Allow"
      ip_address = var.vnet_integration_subnet_cidr
    }

    ip_restriction {
      name       = "deny-all"
      priority   = 300
      action     = "Deny"
      ip_address = "0.0.0.0/0"
    }

    # Per-service IP allows (e.g. login's SSO operator IPs). Listed last so
    # Terraform's block-pairing heuristic doesn't swap names with the static
    # rules above when only some services have overrides.
    dynamic "ip_restriction" {
      for_each = try(local.service_overrides[each.key].extra_ip_allows, [])
      content {
        name       = ip_restriction.value.name
        priority   = ip_restriction.value.priority
        action     = "Allow"
        ip_address = ip_restriction.value.ip_address
      }
    }
  }

  # File-system logging on the login app (kept for SSO troubleshooting).
  # Other services rely on App Insights only.
  dynamic "logs" {
    for_each = each.key == "login" ? [1] : []
    content {
      detailed_error_messages = false
      failed_request_tracing  = false

      application_logs {
        file_system_level = "Verbose"
      }
    }
  }

  app_settings = local.effective_app_settings[each.key]

  tags = local.common_tags
}

# =============================================================================
# Deployment slots — staging slot per web app. Prod-only (enable_deployment_slots
# is false in dev/qa). Inherits the plan's SKU; keep plan on P-tier or it'll
# refuse to create the slot.
# =============================================================================
resource "azurerm_monitor_autoscale_setting" "this" {
  count = var.enable_autoscale ? 1 : 0

  name                = "autoscale-${var.app_service_plan_name}"
  resource_group_name = var.resource_group_name
  location            = var.location
  target_resource_id  = azurerm_service_plan.this.id

  profile {
    name = "default"

    capacity {
      default = var.autoscale_default_capacity
      minimum = var.autoscale_min_capacity
      maximum = var.autoscale_max_capacity
    }

    rule {
      metric_trigger {
        metric_name        = "CpuPercentage"
        metric_resource_id = azurerm_service_plan.this.id
        time_grain         = "PT1M"
        statistic          = "Average"
        time_window        = "PT5M"
        time_aggregation   = "Average"
        operator           = "GreaterThan"
        threshold          = 70
      }
      scale_action {
        direction = "Increase"
        type      = "ChangeCount"
        value     = "1"
        cooldown  = "PT5M"
      }
    }

    rule {
      metric_trigger {
        metric_name        = "CpuPercentage"
        metric_resource_id = azurerm_service_plan.this.id
        time_grain         = "PT1M"
        statistic          = "Average"
        time_window        = "PT5M"
        time_aggregation   = "Average"
        operator           = "LessThan"
        threshold          = 30
      }
      scale_action {
        direction = "Decrease"
        type      = "ChangeCount"
        value     = "1"
        cooldown  = "PT10M"
      }
    }
  }

  tags = local.common_tags
}

resource "azurerm_linux_web_app_slot" "staging" {
  for_each = var.enable_deployment_slots ? {
    for k, v in local.services : k => v
  } : {}

  name           = "staging"
  app_service_id = azurerm_linux_web_app.this[each.key].id

  site_config {
    always_on                         = true
    health_check_path                 = each.value.health_check_path
    health_check_eviction_time_in_min = 2
    vnet_route_all_enabled            = true
    application_stack {
      java_version        = each.value.runtime == "java" ? "21" : null
      java_server         = each.value.runtime == "java" ? "JAVA" : null
      java_server_version = each.value.runtime == "java" ? "21" : null
      python_version      = each.value.runtime == "python" ? "3.11" : null
    }
  }

  app_settings = {
    SPRING_PROFILES_ACTIVE                = var.environment
    APPLICATIONINSIGHTS_CONNECTION_STRING = var.app_insights_connection_string
    WEBSITE_DNS_SERVER                    = "168.63.129.16"
  }

  tags = local.common_tags
}
