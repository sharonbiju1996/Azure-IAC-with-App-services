variable "name" {
  description = "PostgreSQL Flexible Server name. Lowercase alphanumeric + hyphens, 3-63 chars, globally unique."
  type        = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  description = "RG that will hold the server, databases, and private DNS zone (typically the data RG)."
  type        = string
}

variable "postgresql_version" {
  type    = string
  default = "16"
}

variable "sku_name" {
  description = "Compute SKU. Format: <Tier>_<Size>, e.g. Standard_D2ds_v4."
  type        = string
  default     = "Standard_D2ds_v4"
}

variable "storage_mb" {
  description = "Storage in MB. Valid: 32768, 65536, 131072, 262144, 524288, 1048576, 2097152, 4194304, 8388608, 16777216, 33554432."
  type        = number
  default     = 32768
}

variable "delegated_subnet_id" {
  description = "ID of the subnet delegated to Microsoft.DBforPostgreSQL/flexibleServers. Set null to use public networking."
  type        = string
  default     = null
}

variable "vnet_id" {
  description = "VNet ID to link the private DNS zone to. Required when delegated_subnet_id is set."
  type        = string
  default     = null
}

variable "public_network_access_enabled" {
  description = "Enable public network access. Mutually exclusive with delegated_subnet_id."
  type        = bool
  default     = false
}

variable "admin_username" {
  type    = string
  default = "emradmin"
}

variable "admin_password" {
  description = "Admin password. Provide via TF_VAR_postgresql_admin_password or a gitignored secrets.auto.tfvars."
  type        = string
  sensitive   = true
}

variable "high_availability_enabled" {
  type    = bool
  default = false
}

variable "ha_mode" {
  description = "HA mode when high_availability_enabled = true. SameZone is cheaper (no cross-AZ replica); ZoneRedundant is HA-across-AZs."
  type        = string
  default     = "ZoneRedundant"
  validation {
    condition     = contains(["SameZone", "ZoneRedundant"], var.ha_mode)
    error_message = "ha_mode must be SameZone or ZoneRedundant."
  }
}

variable "backup_retention_days" {
  type    = number
  default = 7
  validation {
    condition     = var.backup_retention_days >= 7 && var.backup_retention_days <= 35
    error_message = "backup_retention_days must be between 7 and 35."
  }
}

variable "geo_redundant_backup_enabled" {
  type    = bool
  default = false
}

variable "tags" {
  type    = map(string)
  default = {}
}
