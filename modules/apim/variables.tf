variable "name" {
  description = "APIM instance name. Globally unique, 3-50 chars."
  type        = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  description = "RG that will hold APIM, its public IP, and its diagnostic setting (typically the app RG)."
  type        = string
}

variable "sku_tier" {
  description = "APIM SKU tier. Developer is cheapest with VNet support (no SLA). Premium is production-grade."
  type        = string
  default     = "Developer"
  validation {
    condition     = contains(["Developer", "Basic", "Standard", "Premium", "Consumption"], var.sku_tier)
    error_message = "sku_tier must be one of: Developer, Basic, Standard, Premium, Consumption."
  }
}

variable "sku_capacity" {
  description = "Number of APIM units. Developer and Consumption only support 1."
  type        = number
  default     = 1
}

variable "publisher_email" {
  type = string
}

variable "publisher_name" {
  type = string
}

variable "virtual_network_type" {
  description = "APIM VNet integration mode. None = public; External = public gateway in VNet; Internal = private gateway in VNet."
  type        = string
  default     = "None"
  validation {
    condition     = contains(["None", "External", "Internal"], var.virtual_network_type)
    error_message = "virtual_network_type must be one of: None, External, Internal."
  }
}

variable "subnet_id" {
  description = "Subnet ID where APIM gateway will be deployed. Required when virtual_network_type is External or Internal; ignored when None."
  type        = string
  default     = null
}

variable "apis" {
  description = "Map of api_id -> API config. Each API gets a per-API policy with CORS plus optional JWT validation (jwt_required defaults true; set false on the public auth entry point)."
  type = map(object({
    display_name     = string
    path             = string
    backend_hostname = string
    jwt_required     = optional(bool, true)
    jwt_client_id    = optional(string, null)
    jwt_tenant_id    = optional(string, null)
    protocols        = optional(list(string), ["https"])
  }))
  default = {}
}

variable "api_operation_methods" {
  description = "HTTP methods that get a /* catch-all operation per API. APIM rejects method=\"*\" with a 404 at runtime, so the wildcard is expanded into one explicit operation per method instead. CORS preflight (OPTIONS) is handled by the cors policy, so it's not in this list by default."
  type        = list(string)
  default     = ["GET", "POST", "PUT", "DELETE", "PATCH"]
}

variable "cors_allowed_origins" {
  description = "Origins allowed by the per-API CORS policy."
  type        = list(string)
  default     = ["*"]
}

variable "cors_allowed_methods" {
  description = "HTTP methods allowed by the per-API CORS policy."
  type        = list(string)
  default     = ["GET", "POST", "PUT", "DELETE", "PATCH", "OPTIONS"]
}

variable "cors_allowed_headers" {
  description = "Request headers allowed by the per-API CORS policy."
  type        = list(string)
  default     = ["*"]
}

variable "jwt_tenant_id" {
  description = "Azure AD tenant ID used by validate-jwt's openid-config URL."
  type        = string
  default     = null
}

variable "jwt_client_id" {
  description = "App Registration client ID required as the 'aud' claim by validate-jwt."
  type        = string
  default     = null
}

variable "enable_managed_identity" {
  type    = bool
  default = false
}

variable "tags" {
  type    = map(string)
  default = {}
}
