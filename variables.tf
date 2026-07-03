variable "location" {
  type    = string
  default = "Central India"
}

variable "environment" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}

# ---------------------------------------------------------------------------
# Workspace toggles — shared services (APIM, Front Door, LAW, Defender) live
# in the shared workspace. Flip the relevant toggle to true only in envs
# that own the resource (e.g. firewall/private endpoints in prod only).
# ---------------------------------------------------------------------------
variable "enable_firewall" {
  type    = bool
  default = false
}

variable "enable_monitoring" {
  type    = bool
  default = false
}

variable "enable_private_endpoints" {
  type    = bool
  default = false
}

variable "enable_deployment_slots" {
  description = "Whether to create an App Service deployment slot (staging) per web app. Prod-only."
  type        = bool
  default     = false
}

# ---------------------------------------------------------------------------
# Networking
# ---------------------------------------------------------------------------
variable "vnet_address_space" {
  type = list(string)
}

variable "subnets" {
  type = map(object({
    name             = string
    address_prefixes = list(string)

    service_endpoints = optional(list(string), [])

    private_endpoint_network_policies_enabled     = optional(bool, true)
    private_link_service_network_policies_enabled = optional(bool, true)

    nsg_name         = optional(string)
    route_table_name = optional(string)

    delegation = optional(object({
      name = string
      service_delegation = object({
        name    = string
        actions = list(string)
      })
    }))
  }))
}

variable "network_security_groups" {
  type = map(object({
    name = string
    security_rules = optional(list(object({
      name                       = string
      priority                   = number
      direction                  = string
      access                     = string
      protocol                   = string
      source_port_range          = string
      destination_port_range     = string
      source_address_prefix      = string
      destination_address_prefix = string
    })), [])
  }))
  default = {}
}

variable "route_tables" {
  type = map(object({
    name = string
    routes = optional(list(object({
      name                   = string
      address_prefix         = string
      next_hop_type          = string
      next_hop_in_ip_address = optional(string)
    })), [])
  }))
  default = {}
}

# ---------------------------------------------------------------------------
# Core resource names
# ---------------------------------------------------------------------------
variable "keyvault_name" {
  description = "Globally unique Key Vault name. 3-24 chars, alphanumeric and hyphens."
  type        = string
}

variable "frontend_storage_account_name" {
  description = "Globally unique frontend Storage Account name (microfrontend builds, static assets). 3-24 chars, lowercase alphanumeric only."
  type        = string
}

variable "data_storage_account_name" {
  description = "Globally unique data Storage Account name (patient data). 3-24 chars, lowercase alphanumeric only."
  type        = string
}

variable "servicebus_namespace_name" {
  description = "Globally unique Service Bus namespace name. 6-50 chars, start with letter, end alphanumeric."
  type        = string
}

variable "devops_principal_object_id" {
  description = "Object ID of the DevOps pipeline identity granted 'Key Vault Secrets Officer' on the platform Key Vault."
  type        = string
}

variable "firewall_sku_tier" {
  description = "Azure Firewall SKU tier. Standard is the floor; Premium adds TLS inspection, IDPS, etc."
  type        = string
  default     = "Standard"
  validation {
    condition     = contains(["Standard", "Premium", "Basic"], var.firewall_sku_tier)
    error_message = "firewall_sku_tier must be one of: Standard, Premium, Basic."
  }
}

variable "storage_account_replication_type" {
  description = "Replication for the platform (frontend) storage account. LRS for dev; ZRS/GRS/GZRS for prod."
  type        = string
  default     = "LRS"
  validation {
    condition     = contains(["LRS", "ZRS", "GRS", "RAGRS", "GZRS", "RAGZRS"], var.storage_account_replication_type)
    error_message = "storage_account_replication_type must be a valid Azure Storage replication type."
  }
}

variable "data_account_replication_type" {
  description = "Replication for the data storage account. LRS for dev/qa; ZRS for prod (HIPAA)."
  type        = string
  default     = "LRS"
  validation {
    condition     = contains(["LRS", "ZRS", "GRS", "RAGRS", "GZRS", "RAGZRS"], var.data_account_replication_type)
    error_message = "data_account_replication_type must be a valid Azure Storage replication type."
  }
}

variable "data_soft_delete_retention_days" {
  description = "Soft-delete retention (blobs and containers) on the data storage account. 7 for dev/qa, 30 for prod."
  type        = number
  default     = 7
  validation {
    condition     = var.data_soft_delete_retention_days >= 1 && var.data_soft_delete_retention_days <= 365
    error_message = "data_soft_delete_retention_days must be between 1 and 365."
  }
}

variable "data_versioning_enabled" {
  description = "Enable blob versioning on the data storage account. Required in prod for HIPAA settings."
  type        = bool
  default     = false
}

variable "frontend_storage_public_network_access_enabled" {
  description = "Public network access on the frontend storage account. true in dev so the static-website endpoint is reachable; false in qa/prod."
  type        = bool
  default     = false
}

variable "frontend_storage_allow_nested_items_to_be_public" {
  description = "Allow anonymous-public blobs/containers in the frontend storage account. true in dev for the static-website container; false in qa/prod."
  type        = bool
  default     = false
}

variable "servicebus_sku" {
  description = "Service Bus SKU. Premium is required for private endpoint and private-only network posture."
  type        = string
  default     = "Premium"
  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.servicebus_sku)
    error_message = "servicebus_sku must be one of: Basic, Standard, Premium."
  }
}

variable "servicebus_default_message_ttl" {
  description = "Default TTL for Service Bus topics and subscriptions (ISO-8601 duration)."
  type        = string
  default     = "P14D"
}

variable "postgresql_server_name" {
  description = "PostgreSQL Flexible Server name (e.g. psql-emr-dev-001)."
  type        = string
}

variable "postgresql_sku_name" {
  description = "PostgreSQL compute SKU (e.g. Standard_B1ms for dev, Standard_D2ds_v4 for prod)."
  type        = string
  default     = "Standard_B1ms"
}

variable "postgresql_high_availability_enabled" {
  type    = bool
  default = false
}

variable "postgresql_ha_mode" {
  description = "HA mode when postgresql_high_availability_enabled = true. SameZone is ~50% cheaper than ZoneRedundant."
  type        = string
  default     = "ZoneRedundant"
  validation {
    condition     = contains(["SameZone", "ZoneRedundant"], var.postgresql_ha_mode)
    error_message = "postgresql_ha_mode must be SameZone or ZoneRedundant."
  }
}

variable "postgresql_backup_retention_days" {
  type    = number
  default = 7
  validation {
    condition     = var.postgresql_backup_retention_days >= 7 && var.postgresql_backup_retention_days <= 35
    error_message = "postgresql_backup_retention_days must be between 7 and 35."
  }
}

variable "postgresql_geo_redundant_backup_enabled" {
  type    = bool
  default = false
}

variable "postgresql_admin_password" {
  description = "PostgreSQL admin password. Supply via TF_VAR_postgresql_admin_password or a gitignored secrets.auto.tfvars — never commit a real password."
  type        = string
  sensitive   = true
}

variable "redis_name" {
  description = "Azure Cache for Redis name (e.g. redis-emr-dev-001)."
  type        = string
}

variable "redis_sku_name" {
  description = "Redis SKU. Premium is required for private endpoint."
  type        = string
  default     = "Basic"
  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.redis_sku_name)
    error_message = "redis_sku_name must be Basic, Standard, or Premium."
  }
}

variable "redis_family" {
  description = "C for Basic/Standard, P for Premium."
  type        = string
  default     = "C"
}

variable "redis_capacity" {
  description = "Size slot. Basic/Standard: 0-6. Premium: 1-5."
  type        = number
  default     = 0
}

variable "app_service_plan_name" {
  description = "App Service Plan name (e.g. asp-emr-dev-001)."
  type        = string
}

variable "app_service_name_prefix" {
  description = "Prefix for the 16 backend web app names. Per env so global names don't collide."
  type        = string
}

variable "app_service_plan_sku" {
  description = "App Service Plan SKU. B1 for dev/qa, P1v3+ for prod."
  type        = string
  default     = "B1"
}

variable "enable_autoscale" {
  description = "Attach autoscale rules to the App Service Plan. Requires a plan SKU that supports autoscale (S-tier or higher; B-tier is manual-scale only)."
  type        = bool
  default     = false
}

# ---------------------------------------------------------------------------
# Windows App Service Plan + shell web app. The shell is Node-based and the
# upstream image only ships for Windows, so it can't share the Linux plan
# (asp-emr-*-001). Kept as a standalone resource pair rather than bolted into
# modules/app_service, which is Linux-only by design.
# ---------------------------------------------------------------------------
variable "windows_app_service_plan_name" {
  description = "Windows App Service Plan name for the Node-based shell app (e.g. asp-emr-dev-windows)."
  type        = string
}

variable "windows_app_service_plan_sku" {
  description = "Windows App Service Plan SKU. B2 for dev/qa, P1v3+ for prod."
  type        = string
  default     = "B2"
}

variable "shell_app_service_name" {
  description = "Name of the Windows Node shell web app (e.g. app-techfronz-emr-dev-shell)."
  type        = string
}

variable "app_insights_connection_string" {
  description = "Application Insights connection string passed to all web apps as a runtime app setting. Source: shared workspace output."
  type        = string
  sensitive   = true
}

# ---------------------------------------------------------------------------
# Shared-workspace variables. Left nullable because only envs that enable
# the matching module need to set them; dev/qa leave them empty.
# ---------------------------------------------------------------------------
variable "log_analytics_workspace_name" {
  description = "Log Analytics workspace name. Only used when enable_monitoring = true."
  type        = string
  default     = null
}

variable "log_analytics_workspace_id" {
  description = "Full Log Analytics workspace resource ID. Sourced from the shared workspace outputs; paste after shared apply."
  type        = string
  default     = null
}

variable "app_insights_name" {
  description = "Application Insights resource name. Only used when enable_monitoring = true."
  type        = string
  default     = null
}

variable "log_retention_in_days" {
  description = "Log Analytics retention in days. 30 for dev/qa, 90 for prod."
  type        = number
  default     = 30
}

variable "alert_email" {
  description = "Email address for monitoring alert notifications. Only used when enable_monitoring = true."
  type        = string
  default     = null
}

# ---------------------------------------------------------------------------
# Key Vault network access
# ---------------------------------------------------------------------------
variable "allowed_ip_ranges" {
  description = "IP ranges allowed to reach the Key Vault public endpoint."
  type        = list(string)
  default     = []
}

variable "public_network_access_enabled" {
  description = "Whether the Key Vault public endpoint is reachable. Set false in envs that route exclusively through private endpoints."
  type        = bool
  default     = true
}

# ---------------------------------------------------------------------------
# Login app — extra ip_restriction Allow rules (SSO operator IPs). Distinct
# from allowed_ip_ranges above, which gates the Key Vault public endpoint.
# ---------------------------------------------------------------------------
variable "login_extra_ip_allows" {
  description = "Per-env Allow rules appended to the login app's ip_restriction list."
  type = list(object({
    name       = string
    priority   = number
    ip_address = string
  }))
  default = []
}

variable "global_extra_ip_allows" {
  description = "IP allow rules appended to ALL app services"
  type = list(object({
    name       = string
    priority   = number
    ip_address = string
  }))
  default = []
}

variable "patient_portal_storage_account_name" {
  description = "Name of the patient upload portal storage account"
  type        = string
  default     = "cfpatientportaldev001"
}

variable "app_service_plan_b_name" {
  description = "Second App Service Plan name for ABDM services"
  type        = string
  default     = "asp-emr-dev-002"
}

variable "app_service_plan_b_sku" {
  description = "Second App Service Plan SKU"
  type        = string
  default     = "B3"
}

variable "app_insights_instrumentation_key" {
  description = "Application Insights instrumentation key"
  type        = string
  default     = null
  sensitive   = true
}

variable "create_acr" {
  description = "Whether this environment creates its own ACR. Dev creates acremrcfdev by default; qa reuses it."
  type        = bool
  default     = true
}

variable "acr_name" {
  description = "Name of the ACR to create when create_acr = true. Must be globally unique."
  type        = string
  default     = "acremrcfdev"
}

variable "existing_acr_name" {
  description = "Name of existing ACR to reference when create_acr = false"
  type        = string
  default     = "acremrcfdev"
}

variable "existing_acr_resource_group_name" {
  description = "Resource group of existing ACR to reference when create_acr = false"
  type        = string
  default     = "rg-dev-app"
}
