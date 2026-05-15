variable "location" {
  type = string
}

variable "resource_group_name" {
  description = "RG that will hold the private endpoints and private DNS zones (typically the security RG)."
  type        = string
}

variable "subnet_id" {
  description = "ID of the private_endpoints subnet. Must have private_endpoint_network_policies disabled."
  type        = string
}

variable "vnet_id" {
  description = "ID of the VNet that DNS zones will be linked to for name resolution."
  type        = string
}

variable "keyvault_id" {
  description = "Resource ID of the Key Vault to expose via private endpoint. Leave null to skip."
  type        = string
  default     = null
}

variable "storage_account_id" {
  description = "Resource ID of the Storage Account to expose via private endpoint (blob subresource). Leave null to skip."
  type        = string
  default     = null
}

variable "servicebus_id" {
  description = "Resource ID of the Service Bus namespace to expose via private endpoint. Leave null to skip."
  type        = string
  default     = null
}

variable "app_service_id" {
  description = "Resource ID of the App Service to expose via private endpoint (sites subresource). Leave null to skip."
  type        = string
  default     = null
}

variable "redis_id" {
  description = "Resource ID of the Azure Cache for Redis (Premium tier) to expose via private endpoint. Leave null to skip."
  type        = string
  default     = null
}

variable "tags" {
  type    = map(string)
  default = {}
}
