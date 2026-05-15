variable "name" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  description = "RG that will hold the firewall and its public IP (typically the security RG)."
  type        = string
}

variable "subnet_id" {
  description = "ID of AzureFirewallSubnet. Must be named exactly 'AzureFirewallSubnet'."
  type        = string
}

variable "management_subnet_id" {
  description = "ID of AzureFirewallManagementSubnet. Required when sku_tier = \"Basic\"; must be named exactly 'AzureFirewallManagementSubnet'."
  type        = string
  default     = null
}

variable "sku_tier" {
  type    = string
  default = "Standard"
  validation {
    condition     = contains(["Standard", "Premium", "Basic"], var.sku_tier)
    error_message = "sku_tier must be one of: Standard, Premium, Basic."
  }
  validation {
    condition     = var.sku_tier != "Basic" || var.management_subnet_id != null
    error_message = "management_subnet_id is required when sku_tier = \"Basic\" (Azure Firewall Basic requires AzureFirewallManagementSubnet)."
  }
}

variable "expected_private_ip" {
  description = "Private IP the firewall is expected to receive. Enforced via postcondition because downstream route tables depend on it."
  type        = string
  default     = null
}

variable "tags" {
  type    = map(string)
  default = {}
}
