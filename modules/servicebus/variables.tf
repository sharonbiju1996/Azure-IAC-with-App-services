variable "name" {
  description = "Service Bus namespace name. Globally unique, 6-50 chars, starts with letter, ends alphanumeric."
  type        = string
  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9-]{4,48}[a-zA-Z0-9]$", var.name))
    error_message = "Service Bus namespace name must be 6-50 chars, start with a letter, end alphanumeric, and contain only letters/digits/hyphens."
  }
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  description = "RG that will hold the Service Bus namespace (typically the app RG)."
  type        = string
}

variable "sku" {
  type    = string
  default = "Premium"
  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.sku)
    error_message = "sku must be one of: Basic, Standard, Premium. Premium is required if a private endpoint will attach."
  }
}

variable "capacity" {
  description = "Messaging units for Premium. Valid values: 1, 2, 4, 8, 16. Ignored for Basic/Standard."
  type        = number
  default     = 1
  validation {
    condition     = contains([0, 1, 2, 4, 8, 16], var.capacity)
    error_message = "capacity must be one of 0, 1, 2, 4, 8, 16."
  }
}

variable "max_size_in_megabytes" {
  description = "Per-topic max size. 5120 = 5GB."
  type        = number
  default     = 5120
}

variable "default_message_ttl" {
  description = "ISO8601 duration for default message TTL. 'P14D' = 14 days."
  type        = string
  default     = "P14D"
}

variable "max_delivery_count" {
  description = "Per-subscription max delivery attempts before dead-lettering."
  type        = number
  default     = 10
}

variable "tags" {
  type    = map(string)
  default = {}
}
