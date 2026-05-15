variable "name" {
  description = "Redis cache name. Globally unique, 1-63 chars, alphanumeric and hyphens."
  type        = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  description = "RG that will hold the cache (typically the data RG)."
  type        = string
}

variable "sku_name" {
  type    = string
  default = "Basic"
  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.sku_name)
    error_message = "sku_name must be Basic, Standard, or Premium."
  }
}

variable "family" {
  description = "C for Basic/Standard, P for Premium."
  type        = string
  default     = "C"
  validation {
    condition     = contains(["C", "P"], var.family)
    error_message = "family must be C (Basic/Standard) or P (Premium)."
  }
}

variable "capacity" {
  description = "Size slot. Basic/Standard: 0-6. Premium: 1-5."
  type        = number
  default     = 1
}

variable "redis_version" {
  type    = string
  default = "6"
}

variable "tags" {
  type    = map(string)
  default = {}
}
