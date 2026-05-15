variable "name" {
  description = "Key Vault name. Globally unique, 3-24 chars, alphanumeric and hyphens."
  type        = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  description = "RG that will hold the Key Vault (typically the security RG)."
  type        = string
}

variable "tenant_id" {
  description = "Azure AD tenant ID the vault is homed in."
  type        = string
}

variable "devops_principal_object_id" {
  description = "Object ID of the DevOps pipeline identity that will receive 'Key Vault Secrets Officer' on the vault."
  type        = string
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "vnet_integration_subnet_id" {
  type        = string
  description = "VNet integration subnet ID for Key Vault network rules"
  default     = null
}

variable "allowed_ip_ranges" {
  type        = list(string)
  description = "Allowed IP ranges for Key Vault"
  default     = []
}

variable "public_network_access_enabled" {
  type        = bool
  description = "Whether the Key Vault public endpoint is reachable. With private endpoints in place, set to false."
  default     = true
}
