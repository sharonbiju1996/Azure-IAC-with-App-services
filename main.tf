module "env_resource_groups" {
  source      = "./modules/resource_group_set"
  environment = var.environment
  location    = var.location
  tags = merge(var.tags, {
    project = "azure-platform"
  })
}

data "azurerm_client_config" "current" {}

# ---------------------------------------------------------------------------
# Always-on modules — VNet + core data/app services live in every env.
# ---------------------------------------------------------------------------

module "platform_vnet" {
  source                  = "./modules/vnet"
  vnet_name               = "vnet-${var.environment}-platform"
  location                = var.location
  resource_group_name     = module.env_resource_groups.resource_group_names["network"]
  address_space           = var.vnet_address_space
  subnets                 = var.subnets
  network_security_groups = var.network_security_groups
  route_tables            = var.route_tables

  tags = merge(var.tags, {
    project     = "azure-platform"
    environment = var.environment
  })
}

module "platform_keyvault" {
  source              = "./modules/keyvault"
  name                = var.keyvault_name
  location            = var.location
  resource_group_name = module.env_resource_groups.resource_group_names["security"]
  tenant_id           = data.azurerm_client_config.current.tenant_id

  devops_principal_object_id = var.devops_principal_object_id

  vnet_integration_subnet_id    = module.platform_vnet.subnet_ids["vnet_integration"]
  allowed_ip_ranges             = var.allowed_ip_ranges
  public_network_access_enabled = var.public_network_access_enabled

  tags = merge(var.tags, {
    project     = "azure-platform"
    environment = var.environment
  })
}

module "platform_storage" {
  source                   = "./modules/storage"
  name                     = var.frontend_storage_account_name
  location                 = var.location
  resource_group_name      = module.env_resource_groups.resource_group_names["data"]
  account_replication_type = var.storage_account_replication_type

  data_storage_account_name       = var.data_storage_account_name
  data_account_replication_type   = var.data_account_replication_type
  data_soft_delete_retention_days = var.data_soft_delete_retention_days
  data_versioning_enabled         = var.data_versioning_enabled

  frontend_public_network_access_enabled   = var.frontend_storage_public_network_access_enabled
  frontend_allow_nested_items_to_be_public = var.frontend_storage_allow_nested_items_to_be_public

  devops_principal_object_id = var.devops_principal_object_id

  tags = merge(var.tags, {
    project     = "azure-platform"
    environment = var.environment
  })
}

module "platform_servicebus" {
  source              = "./modules/servicebus"
  name                = var.servicebus_namespace_name
  location            = var.location
  resource_group_name = module.env_resource_groups.resource_group_names["app"]
  sku                 = var.servicebus_sku
  default_message_ttl = var.servicebus_default_message_ttl

  tags = merge(var.tags, {
    project     = "azure-platform"
    environment = var.environment
  })
}

module "platform_postgresql" {
  source              = "./modules/postgresql"
  name                = var.postgresql_server_name
  location            = var.location
  resource_group_name = module.env_resource_groups.resource_group_names["data"]

  delegated_subnet_id           = var.enable_private_endpoints ? module.platform_vnet.subnet_ids["postgresql"] : null
  vnet_id                       = var.enable_private_endpoints ? module.platform_vnet.vnet_id : null
  public_network_access_enabled = !var.enable_private_endpoints

  sku_name                     = var.postgresql_sku_name
  high_availability_enabled    = var.postgresql_high_availability_enabled
  ha_mode                      = var.postgresql_ha_mode
  backup_retention_days        = var.postgresql_backup_retention_days
  geo_redundant_backup_enabled = var.postgresql_geo_redundant_backup_enabled

  admin_password = var.postgresql_admin_password

  tags = merge(var.tags, {
    project     = "azure-platform"
    environment = var.environment
  })
}

module "platform_redis" {
  source              = "./modules/redis"
  name                = var.redis_name
  location            = var.location
  resource_group_name = module.env_resource_groups.resource_group_names["data"]

  sku_name = var.redis_sku_name
  family   = var.redis_family
  capacity = var.redis_capacity

  tags = merge(var.tags, {
    project     = "azure-platform"
    environment = var.environment
  })
}

module "platform_app_service" {
  source                  = "./modules/app_service"
  app_service_plan_name   = var.app_service_plan_name
  app_service_name_prefix = var.app_service_name_prefix
  location                = var.location
  resource_group_name     = module.env_resource_groups.resource_group_names["app"]
  sku_name                = var.app_service_plan_sku

  vnet_integration_subnet_id = module.platform_vnet.subnet_ids["vnet_integration"]
  environment                = var.environment

  # Inbound restrictions — allow only APIM and vnet_integration subnets.
  apim_subnet_cidr             = var.subnets["apim"].address_prefixes[0]
  vnet_integration_subnet_cidr = var.subnets["vnet_integration"].address_prefixes[0]

  app_insights_connection_string = var.app_insights_connection_string
  enable_deployment_slots        = var.enable_deployment_slots
  enable_autoscale               = var.enable_autoscale

  login_extra_ip_allows = var.login_extra_ip_allows

  tags = merge(var.tags, {
    project     = "azure-platform"
    environment = var.environment
  })
}

module "platform_app_service_rbac" {
  source = "./modules/app_service_rbac"

  app_service_principal_ids     = module.platform_app_service.app_service_principal_ids
  keyvault_id                   = module.platform_keyvault.keyvault_id
  patientdocuments_container_id = module.platform_storage.patientdocuments_container_id
  servicebus_id                 = module.platform_servicebus.servicebus_id
  servicebus_topic_ids          = module.platform_servicebus.topic_ids
}

# ---------------------------------------------------------------------------
# Windows shell web app. The shell is Node on Windows, so it gets its own
# Windows App Service Plan — modules/app_service is Linux-only. Same VNet
# integration, identity, and ip_restriction posture as the Linux apps.
# ---------------------------------------------------------------------------
resource "azurerm_service_plan" "windows" {
  name                = var.windows_app_service_plan_name
  location            = var.location
  resource_group_name = module.env_resource_groups.resource_group_names["app"]
  os_type             = "Windows"
  sku_name            = var.windows_app_service_plan_sku

  tags = merge(var.tags, {
    project     = "azure-platform"
    environment = var.environment
    managed_by  = "terraform"
  })
}

resource "azurerm_windows_web_app" "shell" {
  name                = var.shell_app_service_name
  location            = var.location
  resource_group_name = module.env_resource_groups.resource_group_names["app"]
  service_plan_id     = azurerm_service_plan.windows.id

  https_only                = true
  virtual_network_subnet_id = module.platform_vnet.subnet_ids["vnet_integration"]

  identity {
    type = "SystemAssigned"
  }

  site_config {
    minimum_tls_version               = "1.2"
    always_on                         = true
    health_check_path                 = "/health"
    health_check_eviction_time_in_min = 2
    vnet_route_all_enabled            = true

    application_stack {
      node_version = "~20"
    }

    ip_restriction {
      name       = "allow-apim"
      priority   = 100
      action     = "Allow"
      ip_address = var.subnets["apim"].address_prefixes[0]
    }

    ip_restriction {
      name       = "allow-vnet-integration"
      priority   = 200
      action     = "Allow"
      ip_address = var.subnets["vnet_integration"].address_prefixes[0]
    }

    ip_restriction {
      name       = "deny-all"
      priority   = 300
      action     = "Deny"
      ip_address = "0.0.0.0/0"
    }
  }

  app_settings = {
    APPLICATIONINSIGHTS_CONNECTION_STRING = var.app_insights_connection_string
    WEBSITE_DNS_SERVER                    = "168.63.129.16"
    WEBSITE_NODE_DEFAULT_VERSION          = "~20"
  }

  tags = merge(var.tags, {
    project     = "azure-platform"
    environment = var.environment
    managed_by  = "terraform"
  })
}

module "platform_policy" {
  source = "./modules/policy"

  resource_group_names = [
    module.env_resource_groups.resource_group_names["network"],
    module.env_resource_groups.resource_group_names["security"],
    module.env_resource_groups.resource_group_names["app"],
    module.env_resource_groups.resource_group_names["data"],
    module.env_resource_groups.resource_group_names["monitor"],
  ]
}

# ---------------------------------------------------------------------------
# Conditional modules — gated by enable_* flags. Shared services (APIM, FD,
# LAW, Defender) live in the shared workspace in normal operation; these
# blocks stay here so a single env CAN still stand them up when needed.
# ---------------------------------------------------------------------------

module "platform_firewall" {
  source = "./modules/firewall"
  count  = var.enable_firewall ? 1 : 0

  name                = "afw-${var.environment}-platform"
  location            = var.location
  resource_group_name = module.env_resource_groups.resource_group_names["security"]
  subnet_id           = module.platform_vnet.subnet_ids["AzureFirewallSubnet"]
  # Basic SKU requires AzureFirewallManagementSubnet; pass it through only when present.
  management_subnet_id = lookup(module.platform_vnet.subnet_ids, "AzureFirewallManagementSubnet", null)
  sku_tier             = var.firewall_sku_tier
  # Azure reserves .0-.3 + broadcast in every subnet, so .4 is always the
  # first allocatable IP (dev=10.0.4.4, qa=10.1.4.4, prod=10.2.4.4).
  expected_private_ip = cidrhost(var.subnets["AzureFirewallSubnet"].address_prefixes[0], 4)

  tags = merge(var.tags, {
    project     = "azure-platform"
    environment = var.environment
  })
}

module "platform_monitoring" {
  source = "./modules/monitoring"
  count  = var.enable_monitoring ? 1 : 0

  resource_group_name = module.env_resource_groups.resource_group_names["monitor"]
  location            = var.location

  log_analytics_workspace_name = var.log_analytics_workspace_name
  app_insights_name            = var.app_insights_name
  log_retention_in_days        = var.log_retention_in_days
  alert_email                  = var.alert_email

  # Diagnostic settings targets — env-local resources only. APIM and Front Door
  # live in the shared/ workspace and wire their own diag settings there.
  firewall_id        = one(module.platform_firewall[*].firewall_id)
  keyvault_id        = module.platform_keyvault.keyvault_id
  servicebus_id      = module.platform_servicebus.servicebus_id
  postgresql_id      = module.platform_postgresql.postgresql_id
  redis_id           = module.platform_redis.redis_id
  storage_account_id = module.platform_storage.storage_account_id

  # Metric alert targets
  app_service_plan_id = module.platform_app_service.app_service_plan_id
  app_service_ids     = module.platform_app_service.app_service_ids

  tags = merge(var.tags, {
    project     = "azure-platform"
    environment = var.environment
  })
}

module "platform_private_endpoints" {
  source = "./modules/private_endpoints"
  count  = var.enable_private_endpoints ? 1 : 0

  location            = var.location
  resource_group_name = module.env_resource_groups.resource_group_names["security"]
  subnet_id           = module.platform_vnet.subnet_ids["private_endpoints"]
  vnet_id             = module.platform_vnet.vnet_id

  keyvault_id        = module.platform_keyvault.keyvault_id
  storage_account_id = module.platform_storage.storage_account_id
  # Service Bus private endpoint requires Premium SKU.
  servicebus_id = var.servicebus_sku == "Premium" ? module.platform_servicebus.servicebus_id : null
  # Azure Cache for Redis private endpoint also requires Premium SKU.
  redis_id = var.redis_sku_name == "Premium" ? module.platform_redis.redis_id : null

  tags = merge(var.tags, {
    project     = "azure-platform"
    environment = var.environment
  })
}
