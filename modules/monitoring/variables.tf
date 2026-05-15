variable "log_analytics_workspace_name" {
  description = "Log Analytics workspace name (e.g. log-emr-dev-001)."
  type        = string
}

variable "app_insights_name" {
  description = "Application Insights resource name (e.g. appi-emr-dev-001)."
  type        = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  description = "RG for monitoring resources (typically rg-{env}-monitor, or shared monitor RG)."
  type        = string
}

variable "log_retention_in_days" {
  description = "Log Analytics retention. 30 for dev/qa, 90 for prod."
  type        = number
  default     = 30
  validation {
    condition     = var.log_retention_in_days >= 30 && var.log_retention_in_days <= 730
    error_message = "log_retention_in_days must be between 30 and 730."
  }
}

variable "alert_email" {
  description = "Email address for alert notifications."
  type        = string
}

# ---------------------------------------------------------------------------
# Resource IDs — diagnostic settings targets. Nullable: pass null for any
# resource that doesn't exist in the current workspace, and the matching
# diagnostic setting is skipped instead of failing.
# ---------------------------------------------------------------------------
variable "firewall_id" {
  description = "Azure Firewall resource ID. Pass null to skip its diagnostic setting."
  type        = string
  default     = null
}

variable "keyvault_id" {
  description = "Key Vault resource ID. Pass null to skip."
  type        = string
  default     = null
}

variable "servicebus_id" {
  description = "Service Bus namespace resource ID. Pass null to skip."
  type        = string
  default     = null
}

variable "postgresql_id" {
  description = "PostgreSQL Flexible Server resource ID. Pass null to skip."
  type        = string
  default     = null
}

variable "redis_id" {
  description = "Azure Cache for Redis resource ID. Pass null to skip."
  type        = string
  default     = null
}

variable "storage_account_id" {
  description = "Storage Account resource ID. Pass null to skip."
  type        = string
  default     = null
}

variable "frontdoor_id" {
  description = "Front Door profile resource ID. Used by frontdoor metric alerts only; diag setting lives in shared/main.tf to avoid unknown-value for_each."
  type        = string
  default     = null
}

variable "frontdoor_alerts_enabled" {
  type        = bool
  default     = false
  description = "Enable Front Door metric alerts"
}

# ---------------------------------------------------------------------------
# Resource IDs — metric alert targets
# ---------------------------------------------------------------------------
variable "app_service_plan_id" {
  description = "App Service Plan resource ID (for CPU alerts). Pass null to skip."
  type        = string
  default     = null
}

variable "app_service_ids" {
  description = "Map of service key -> web app resource ID."
  type        = map(string)
  default     = {}
}

variable "tags" {
  type    = map(string)
  default = {}
}
