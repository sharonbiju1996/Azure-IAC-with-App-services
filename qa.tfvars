# ---------------------------------------------------------------------------
# Environment
# ---------------------------------------------------------------------------
environment = "qa"
location    = "Central India"

# ---------------------------------------------------------------------------
# Workspace toggles — qa mirrors dev: shared services (APIM/FD/LAW/Defender)
# live in the shared workspace, no firewall, no private endpoints.
# ---------------------------------------------------------------------------
enable_firewall          = false
enable_monitoring        = false
enable_private_endpoints = false
enable_deployment_slots  = false

# ---------------------------------------------------------------------------
# Globally unique resource names
# ---------------------------------------------------------------------------
keyvault_name                 = "kv-carefronz-qa-001"
frontend_storage_account_name = "microfrontendbuildsqa"
data_storage_account_name     = "qadatauploaded"
servicebus_namespace_name     = "sb-carefronz-qa-001"
postgresql_server_name        = "psql-emr-qa-001"
redis_name                    = "redis-emr-qa-001"
app_service_plan_name         = "asp-emr-qa-001"
app_service_name_prefix       = "app-carefronz-emr-qa"
windows_app_service_plan_name = "asp-emr-qa-windows"
shell_app_service_name        = "app-carefronz-emr-qa-shell"

# ---------------------------------------------------------------------------
# Identity
# ---------------------------------------------------------------------------
devops_principal_object_id = "131c6d5f-404d-45b8-ad87-ee8f1c0485a1"

# ---------------------------------------------------------------------------
# Key Vault network access — qa mirrors dev (no PE), VNet integration only.
# ---------------------------------------------------------------------------
public_network_access_enabled = true
allowed_ip_ranges             = ["117.205.221.251/32"]

# ---------------------------------------------------------------------------
# Login app — SSO operator IPs (mirrored from dev to preserve the prior
# hardcoded behavior; trim if qa is supposed to be tighter).
# ---------------------------------------------------------------------------
login_extra_ip_allows = [
  { name = "AllowMyIP", priority = 100, ip_address = "117.216.235.104/32" },
  { name = "AllowMyIP3", priority = 98, ip_address = "117.205.219.202/32" },
]

# ---------------------------------------------------------------------------
# Module settings — qa matches dev sizing for cost parity; bump individual
# SKUs here if you need prod-parity testing in qa.
# ---------------------------------------------------------------------------
storage_account_replication_type = "LRS"
frontend_storage_public_network_access_enabled   = true
frontend_storage_allow_nested_items_to_be_public = true
data_account_replication_type    = "LRS"
data_soft_delete_retention_days  = 7
data_versioning_enabled          = false
servicebus_sku                   = "Standard" # no private endpoint in qa
servicebus_default_message_ttl   = "P3D"

# PostgreSQL — smallest Burstable SKU, no HA, 7d backup, no geo
postgresql_sku_name                     = "B_Standard_B1ms"
postgresql_high_availability_enabled    = false
postgresql_backup_retention_days        = 7
postgresql_geo_redundant_backup_enabled = false

# IMPORTANT: never commit a real password. Supply via
# TF_VAR_postgresql_admin_password, gitignored secrets.auto.tfvars, or CI.
postgresql_admin_password = "REPLACE_BEFORE_APPLY"

# Redis — Basic C0 (250 MB), no private endpoint
redis_sku_name = "Basic"
redis_family   = "C"
redis_capacity = 0

# App Service — B1 plan, no deployment slots in qa
app_service_plan_sku = "P2v3"
enable_autoscale     = false # B1 doesn't support autoscale; would require S1+

# Windows plan — separate from the Linux plan above, hosts the Node shell app.
windows_app_service_plan_sku = "B2"

# ---------------------------------------------------------------------------
# Shared-workspace outputs — paste from the shared stack after it's applied:
#   terraform -chdir=shared output -raw app_insights_connection_string
#   terraform -chdir=shared output law_id
# ---------------------------------------------------------------------------
log_analytics_workspace_id     = "/subscriptions/485bee82-6878-4988-8e70-eedc182e219e/resourceGroups/rg-shared-sentinel/providers/Microsoft.OperationalInsights/workspaces/log-emr-shared-001"
app_insights_connection_string = "InstrumentationKey=9e372639-8b39-463f-8815-9699e8690028;IngestionEndpoint=https://centralindia-0.in.applicationinsights.azure.com/;LiveEndpoint=https://centralindia.livediagnostics.monitor.azure.com/;ApplicationId=8d571bf2-ef97-404c-92ce-82d15d5e982f"

# ---------------------------------------------------------------------------
# Tags
# ---------------------------------------------------------------------------
tags = {
  owner       = "platform-team"
  cost_center = "engineering"
  project     = "azure-platform"
}

# ---------------------------------------------------------------------------
# Networking — 6 subnets (no AzureFirewallSubnet in qa), no route tables
# ---------------------------------------------------------------------------
vnet_address_space = ["10.1.0.0/16"]

subnets = {
  apim = {
    name              = "snet-apim"
    address_prefixes  = ["10.1.1.0/26"]
    nsg_name          = "apim"
    service_endpoints = ["Microsoft.Web"]
  }

  private_endpoints = {
    name                                      = "snet-private-endpoints"
    address_prefixes                          = ["10.1.2.0/24"]
    private_endpoint_network_policies_enabled = false
    nsg_name                                  = "private_endpoints"
  }

  vnet_integration = {
    name              = "snet-vnet-integration"
    address_prefixes  = ["10.1.3.0/24"]
    nsg_name          = "appsvc_integration"
    service_endpoints = ["Microsoft.Web", "Microsoft.KeyVault"]

    delegation = {
      name = "appservice-delegation"
      service_delegation = {
        name    = "Microsoft.Web/serverFarms"
        actions = ["Microsoft.Network/virtualNetworks/subnets/action"]
      }
    }
  }

  azure_devops = {
    name             = "snet-azure-devops"
    address_prefixes = ["10.1.5.0/26"]
    nsg_name         = "azure_devops"
  }

  postgresql = {
    name             = "snet-postgresql"
    address_prefixes = ["10.1.6.0/24"]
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
    address_prefixes = ["10.1.7.0/24"]
    nsg_name         = "redis"
  }
}

network_security_groups = {
  apim = {
    name           = "nsg-apim"
    security_rules = []
  }

  private_endpoints = {
    name = "nsg-private-endpoints"
    security_rules = [
      {
        # Allow PEs to serve traffic from the App Service integration subnet.
        name                       = "allow-in-from-vnet-integration"
        priority                   = 100
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "*"
        source_port_range          = "*"
        destination_port_range     = "*"
        source_address_prefix      = "10.1.3.0/24"
        destination_address_prefix = "*"
      },
      {
        # Reserved for APIM once enable_apim = true. Harmless while APIM is off.
        name                       = "allow-in-from-apim"
        priority                   = 110
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "*"
        source_port_range          = "*"
        destination_port_range     = "*"
        source_address_prefix      = "10.1.1.0/26"
        destination_address_prefix = "*"
      },
      {
        # Explicit deny for anything else inbound.
        name                       = "deny-in-all"
        priority                   = 4000
        direction                  = "Inbound"
        access                     = "Deny"
        protocol                   = "*"
        source_port_range          = "*"
        destination_port_range     = "*"
        source_address_prefix      = "*"
        destination_address_prefix = "*"
      },
    ]
  }

  appsvc_integration = {
    name = "nsg-vnet-integration"
    security_rules = [
      {
        name                       = "allow-out-postgresql-5432"
        priority                   = 100
        direction                  = "Outbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "5432"
        source_address_prefix      = "VirtualNetwork"
        destination_address_prefix = "10.1.6.0/24"
      },
      {
        name                       = "allow-out-redis-6380"
        priority                   = 110
        direction                  = "Outbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "6380"
        source_address_prefix      = "VirtualNetwork"
        destination_address_prefix = "10.1.7.0/24"
      },
      {
        # Outbound HTTPS to public internet (external APIs, package mirrors).
        name                       = "allow-out-https-internet"
        priority                   = 120
        direction                  = "Outbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "443"
        source_address_prefix      = "*"
        destination_address_prefix = "Internet"
      },
      {
        # Outbound HTTPS to Azure control/data plane (KV, Storage, SB, etc.).
        name                       = "allow-out-https-azurecloud"
        priority                   = 130
        direction                  = "Outbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "443"
        source_address_prefix      = "*"
        destination_address_prefix = "AzureCloud"
      },
    ]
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
        source_address_prefix      = "10.1.3.0/24"
        destination_address_prefix = "*"
      },
      {
        # Dev DB tooling (psql, pgAdmin, DataGrip) connects from the
        # azure_devops self-hosted agents / jump subnet.
        name                       = "allow-in-5432-from-azure-devops"
        priority                   = 110
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "5432"
        source_address_prefix      = "10.1.5.0/26"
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
        source_address_prefix      = "10.1.3.0/24"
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
        source_address_prefix      = "10.1.3.0/24"
        destination_address_prefix = "*"
      },
    ]
  }
}

route_tables = {}

# ---------------------------------------------------------------------------
# Added to match dev.tfvars parity
# ---------------------------------------------------------------------------
global_extra_ip_allows = [
  { name = "allow-apim-public", priority = 90, ip_address = "4.187.234.53/32" },
]
patient_portal_storage_account_name = "cfpatientportalqa001"
app_service_plan_b_name             = "asp-emr-qa-002"
app_service_plan_b_sku              = "P1v3"
app_insights_instrumentation_key    = "9e372639-8b39-463f-8815-9699e8690028"
create_acr = false
