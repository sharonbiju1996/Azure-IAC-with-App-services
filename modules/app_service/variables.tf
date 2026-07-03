variable "app_service_plan_name" {
  description = "App Service Plan name (e.g. asp-emr-dev-001)."
  type        = string
}

variable "app_service_name_prefix" {
  description = "Prefix prepended to each web app name. Final name = '<prefix>-<service_key>'. Per env so global names don't collide."
  type        = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  description = "RG that will hold the plan and all 16 web apps (typically the app RG)."
  type        = string
}

variable "sku_name" {
  description = "Service Plan SKU. B2 for dev/qa, P2v3 for prod."
  type        = string
  default     = "B2"
}

variable "vnet_integration_subnet_id" {
  description = "Subnet for outbound VNet integration. Must be delegated to Microsoft.Web/serverFarms."
  type        = string
}

variable "apim_subnet_cidr" {
  description = "CIDR of the APIM subnet. Used in inbound ip_restriction to allow traffic from APIM."
  type        = string
}

variable "vnet_integration_subnet_cidr" {
  description = "CIDR of the vnet_integration subnet. Used in inbound ip_restriction to allow intra-plan traffic."
  type        = string
}

variable "environment" {
  description = "Environment name. Used as SPRING_PROFILES_ACTIVE for Java services."
  type        = string
}

variable "app_insights_connection_string" {
  description = "Application Insights connection string. Provided as a runtime app setting to all services."
  type        = string
  sensitive   = true
}

variable "enable_deployment_slots" {
  description = "Create a staging deployment slot per web app. Prod-only; requires a plan SKU that supports slots (P-tier)."
  type        = bool
  default     = false
}

variable "enable_autoscale" {
  description = "Attach an autoscale setting to the App Service Plan. Requires a SKU that supports autoscale (S-tier or P-tier; B-tier is manual scale only)."
  type        = bool
  default     = false
}

variable "autoscale_default_capacity" {
  type    = number
  default = 1
}

variable "autoscale_min_capacity" {
  type    = number
  default = 1
}

variable "autoscale_max_capacity" {
  type    = number
  default = 3
}

variable "login_extra_ip_allows" {
  description = "Per-env Allow rules appended to the login app's ip_restriction list (e.g. SSO operator IPs)."
  type = list(object({
    name       = string
    priority   = number
    ip_address = string
  }))
  default = []
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace ID for diagnostic settings"
  type        = string
  default     = null
}

variable "global_extra_ip_allows" {
  description = "IP allow rules appended to ALL app services (e.g. APIM public IP)."
  type = list(object({
    name       = string
    priority   = number
    ip_address = string
  }))
  default = []
}

variable "worker_count" {
  description = "Number of workers for the App Service Plan"
  type        = number
  default     = 1
}

variable "app_service_plan_b_name" {
  description = "Second App Service Plan name"
  type        = string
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

variable "shell_app_service_name" {
  description = "Name of the Windows shell app service"
  type        = string
}

variable "windows_app_service_plan_name" {
  description = "Name of the Windows app service plan"
  type        = string
}

variable "windows_app_service_plan_sku" {
  description = "SKU of the Windows app service plan"
  type        = string
  default     = "B2"
}

variable "shell_cors_allowed_origins" {
  description = "CORS allowed origins for shell app"
  type        = list(string)
  default     = []
}
