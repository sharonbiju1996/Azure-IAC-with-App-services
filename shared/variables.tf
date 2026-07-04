variable "environment" {
  description = "Always 'shared' for this workspace — drives tags."
  type        = string
  default     = "shared"
}

variable "location" {
  type    = string
  default = "Central India"
}

variable "tags" {
  type = map(string)
  default = {
    owner       = "platform-team"
    cost_center = "engineering"
    project     = "azure-platform"
  }
}

variable "create_management_locks" {
  description = "Pass-through to shared_resource_groups: whether to create CanNotDelete locks on the shared RGs. Set false when the apply principal lacks Owner / User Access Administrator."
  type        = bool
  default     = true
}

# ---------------------------------------------------------------------------
# Monitoring (LAW + App Insights)
# ---------------------------------------------------------------------------
variable "log_analytics_workspace_name" {
  type = string
}

variable "app_insights_name" {
  type = string
}

variable "log_retention_in_days" {
  type    = number
  default = 30
}

variable "alert_email" {
  type = string
}

# ---------------------------------------------------------------------------
# APIM
# ---------------------------------------------------------------------------
variable "apim_name" {
  type = string
}

variable "apim_sku_tier" {
  type    = string
  default = "Developer"
}

variable "apim_publisher_email" {
  type = string
}

variable "apim_publisher_name" {
  type = string
}

variable "apim_enable_managed_identity" {
  type    = bool
  default = false
}

variable "apim_jwt_tenant_id" {
  description = "Azure AD tenant ID used by the per-API validate-jwt policy."
  type        = string
  default     = null
}

variable "apim_jwt_client_id" {
  description = "App Registration client ID required as the 'aud' claim by the per-API validate-jwt policy."
  type        = string
  default     = null
}

# ---------------------------------------------------------------------------
# Front Door
# ---------------------------------------------------------------------------
variable "frontdoor_name" {
  type = string
}

variable "waf_mode" {
  type    = string
  default = "Prevention"
}

variable "custom_domain_host_name" {
  type    = string
  default = "*.myh.com"
}

variable "keyvault_certificate_name" {
  type    = string
  default = "myh-wildcard-cert"
}

# ---------------------------------------------------------------------------
# Defender
# ---------------------------------------------------------------------------
variable "security_contact_email" {
  type = string
}

# ---------------------------------------------------------------------------
# External inputs needed by APIM (Internal VNet) + Front Door (KV cert,
# storage origin). The shared workspace does NOT own VNet, KV, or storage;
# those come from an upstream network/security stack. Pipe their IDs in via
# tfvars (or TF_VAR_* env vars) after those stacks are applied.
# ---------------------------------------------------------------------------
variable "apim_apis" {
  description = "Map of api_id -> APIM API config (display_name, path, backend_hostname, optional jwt_required, optional protocols). Consumed by the APIM module to create APIs and per-API CORS+JWT policies."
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

variable "frontdoor_keyvault_id" {
  description = "Key Vault resource ID holding the wildcard cert."
  type        = string
  default     = null
}

variable "frontdoor_keyvault_uri" {
  description = "Key Vault vault URI (e.g. https://<name>.vault.azure.net/)."
  type        = string
  default     = null
}

variable "frontdoor_storage_account_id" {
  description = "Storage Account ID for the Front Door static origin."
  type        = string
  default     = null
}

variable "frontdoor_storage_blob_hostname" {
  description = "Storage blob hostname (no protocol)."
  type        = string
  default     = null
}

variable "frontdoor_enable_custom_domain" {
  description = "Whether to attach the wildcard custom domain + KV cert. Keep false until the KV certificate has the full chain (leaf + intermediate + root)."
  type        = bool
  default     = false
}

variable "frontdoor_custom_domains" {
  description = "Map of environment name to custom domain hostname"
  type        = map(string)
  default     = {}
}

variable "frontdoor_shell_hostname" {
  description = "Shell app service hostname"
  type        = string
  default     = null
}

variable "frontdoor_abha_ui_hostname" {
  description = "Hostname of abdm-m1-ui app service for abha.careforz.com"
  type        = string
  default     = null
}

variable "entra_verification_txt" {
  description = "Microsoft Entra domain verification TXT record value"
  type        = string
  default     = null
}


variable "frontdoor_qa_shell_hostname" {
  type    = string
  default = null
}

variable "frontdoor_abha_qa_hostname" {
  type    = string
  default = null
}

variable "frontdoor_patient_dev_hostname" {
  type    = string
  default = null
}

variable "frontdoor_patient_qa_hostname" {
  type    = string
  default = null
}

variable "frontdoor_qa_storage_blob_hostname" {
  type    = string
  default = null
}