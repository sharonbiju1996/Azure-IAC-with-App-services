# ---------------------------------------------------------------------------
# Environment
# ---------------------------------------------------------------------------
environment = "prod"
location    = "Central India"

# ---------------------------------------------------------------------------
# Workspace toggles — prod owns firewall, monitoring, defender, and PEs.
# APIM + Front Door continue to live in the shared workspace.
# ---------------------------------------------------------------------------
enable_firewall          = true
enable_monitoring        = true
enable_private_endpoints = true
enable_deployment_slots  = true

# ---------------------------------------------------------------------------
# Globally unique resource names
# ---------------------------------------------------------------------------
keyvault_name                 = "kv-techfronz-prod-001"
frontend_storage_account_name = "microfrontendbuildsprod"
data_storage_account_name     = "additionaldatauploaded"
servicebus_namespace_name     = "sb-techfronz-prod-001"
postgresql_server_name        = "psql-emr-prod-001"
redis_name                    = "redis-emr-prod-001"
app_service_plan_name         = "asp-emr-prod-001"
app_service_name_prefix       = "app-techfronz-emr-prod"
windows_app_service_plan_name = "asp-emr-prod-windows"
shell_app_service_name        = "app-techfronz-emr-prod-shell"

log_analytics_workspace_name = "log-emr-prod-001"
app_insights_name            = "appi-emr-prod-001"

# ---------------------------------------------------------------------------
# Identity
# ---------------------------------------------------------------------------
devops_principal_object_id = "7657ae9c-5da7-4ead-bb1d-e7ab6d1e7342"

# ---------------------------------------------------------------------------
# Key Vault network access — prod is PE-only; public endpoint stays disabled.
# ---------------------------------------------------------------------------
public_network_access_enabled = false

# ---------------------------------------------------------------------------
# Login app — SSO operator IPs (mirrored from dev to preserve the prior
# hardcoded behavior; trim if prod is supposed to be tighter).
# ---------------------------------------------------------------------------
login_extra_ip_allows = [
  { name = "AllowMyIP", priority = 100, ip_address = "117.216.235.104/32" },
  { name = "AllowMyIP3", priority = 98, ip_address = "117.205.219.202/32" },
]

# ---------------------------------------------------------------------------
# Module settings — prod-grade sizing and HA
# ---------------------------------------------------------------------------
firewall_sku_tier                = "Basic" # ~$288/mo vs $912 for Standard
storage_account_replication_type = "ZRS"
data_account_replication_type    = "ZRS"
data_soft_delete_retention_days  = 30
data_versioning_enabled          = true
servicebus_sku                   = "Standard" # downgraded from Premium for cost; loses PE + private-only posture
servicebus_default_message_ttl   = "P14D"

postgresql_sku_name                     = "Standard_D2ds_v4"
postgresql_high_availability_enabled    = true
postgresql_ha_mode                      = "SameZone" # cheaper than ZoneRedundant
postgresql_backup_retention_days        = 35
postgresql_geo_redundant_backup_enabled = false

postgresql_admin_password = "REPLACE_BEFORE_APPLY"

redis_sku_name = "Standard"
redis_family   = "C"
redis_capacity = 1

app_service_plan_sku = "P1v3"
enable_autoscale     = true

# Windows plan — separate from the Linux plan above, hosts the Node shell app.
windows_app_service_plan_sku = "P1v3"

app_insights_connection_string = "REPLACE_BEFORE_APPLY"

# Monitoring — 90-day retention for prod, alert email
log_retention_in_days = 90
alert_email           = "alerts@myh.com"

# ---------------------------------------------------------------------------
# Tags
# ---------------------------------------------------------------------------
tags = {
  owner       = "platform-team"
  cost_center = "engineering"
  project     = "azure-platform"
}

# ---------------------------------------------------------------------------
# Networking
# ---------------------------------------------------------------------------
vnet_address_space = ["10.2.0.0/16"]

subnets = {
  apim = {
    name              = "snet-apim"
    address_prefixes  = ["10.2.1.0/26"]
    nsg_name          = "apim"
    route_table_name  = "default"
    service_endpoints = ["Microsoft.Web"]
  }

  private_endpoints = {
    name                                      = "snet-private-endpoints"
    address_prefixes                          = ["10.2.2.0/24"]
    private_endpoint_network_policies_enabled = false
    nsg_name                                  = "private_endpoints"
  }

  vnet_integration = {
    name              = "snet-vnet-integration"
    address_prefixes  = ["10.2.3.0/24"]
    nsg_name          = "appsvc_integration"
    route_table_name  = "default"
    service_endpoints = ["Microsoft.Web", "Microsoft.KeyVault"]

    delegation = {
      name = "appservice-delegation"
      service_delegation = {
        name    = "Microsoft.Web/serverFarms"
        actions = ["Microsoft.Network/virtualNetworks/subnets/action"]
      }
    }
  }

  AzureFirewallSubnet = {
    name             = "AzureFirewallSubnet"
    address_prefixes = ["10.2.4.0/26"]
  }

  # Required by Azure Firewall Basic SKU. Must be named exactly
  # "AzureFirewallManagementSubnet". /26 minimum.
  AzureFirewallManagementSubnet = {
    name             = "AzureFirewallManagementSubnet"
    address_prefixes = ["10.2.8.0/26"]
  }

  azure_devops = {
    name             = "snet-azure-devops"
    address_prefixes = ["10.2.5.0/26"]
    nsg_name         = "azure_devops"
    route_table_name = "default"
  }

  postgresql = {
    name             = "snet-postgresql"
    address_prefixes = ["10.2.6.0/24"]
    nsg_name         = "postgresql"

    delegation = {
      name = "postgresql-flex-delegation"
      service_delegation = {
        name    = "Microsoft.DBforPostgreSQL/flexibleServers"
        actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
      }
    }
  }

  redis = {
    name             = "snet-redis"
    address_prefixes = ["10.2.7.0/24"]
    nsg_name         = "redis"
  }
}

network_security_groups = {
  apim = {
    name           = "nsg-apim"
    security_rules = []
  }

  private_endpoints = {
    name           = "nsg-private-endpoints"
    security_rules = []
  }

  appsvc_integration = {
    name           = "nsg-vnet-integration"
    security_rules = []
  }

  azure_devops = {
    name           = "nsg-azure-devops"
    security_rules = []
  }

  # PostgreSQL subnet is delegated to Microsoft.DBforPostgreSQL; Azure manages
  # the default-deny for us. Adding an explicit deny-all conflicts with the
  # delegation, so we only attach explicit allows.
  postgresql = {
    name = "nsg-postgresql"
    security_rules = [
      {
        name                       = "allow-in-5432-from-vnet-integration"
        priority                   = 100
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "5432"
        source_address_prefix      = "10.2.3.0/24"
        destination_address_prefix = "*"
      },
      {
        # DB tooling connects from the azure_devops self-hosted agents /
        # jump subnet. Prod access from this path should be heavily gated
        # at the identity layer in addition to this network allowance.
        name                       = "allow-in-5432-from-azure-devops"
        priority                   = 110
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "5432"
        source_address_prefix      = "10.2.5.0/26"
        destination_address_prefix = "*"
      },
    ]
  }

  # Redis subnet also has special-case Azure handling; keep it to explicit
  # allows only, no deny-all.
  redis = {
    name = "nsg-redis"
    security_rules = [
      {
        name                       = "allow-in-6380-from-vnet-integration"
        priority                   = 100
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "6380"
        source_address_prefix      = "10.2.3.0/24"
        destination_address_prefix = "*"
      },
      {
        name                       = "allow-in-6379-from-vnet-integration"
        priority                   = 110
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "6379"
        source_address_prefix      = "10.2.3.0/24"
        destination_address_prefix = "*"
      },
    ]
  }
}

route_tables = {
  default = {
    name = "rt-default"
    routes = [
      {
        name                   = "default-to-firewall"
        address_prefix         = "0.0.0.0/0"
        next_hop_type          = "VirtualAppliance"
        next_hop_in_ip_address = "10.2.4.4"
      }
    ]
  }

  firewall = {
    name   = "rt-firewall"
    routes = []
  }
}
