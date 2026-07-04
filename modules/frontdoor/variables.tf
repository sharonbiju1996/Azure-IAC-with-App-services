variable "name" {
  description = "Front Door profile name (e.g. afd-emr-dev-001). Globally unique."
  type        = string
}

variable "resource_group_name" {
  description = "RG that will hold the FD profile and WAF policy (typically the shared-frontdoor RG)."
  type        = string
}

variable "location" {
  description = "Location of origin resources (APIM, Storage). Used in private link blocks. Front Door itself is global."
  type        = string
}

variable "keyvault_id" {
  description = "Key Vault resource ID. FD managed identity is granted Key Vault Secrets User so it can read SSL certificates."
  type        = string
}

variable "apim_id" {
  description = "APIM resource ID. Used as private link target for the apim origin."
  type        = string
}

variable "apim_gateway_url" {
  description = "APIM gateway URL (e.g. https://apim-emr-dev-001.azure-api.net). Hostname is extracted for origin config."
  type        = string
}

variable "storage_account_id" {
  description = "Storage Account resource ID. Used as private link target for the static origin."
  type        = string
}

variable "storage_blob_hostname" {
  description = "Storage Account blob hostname without protocol (e.g. microfrontendbuildstf001.blob.core.windows.net)."
  type        = string
}

variable "custom_domain_host_name" {
  description = "Custom domain to attach (e.g. *.myh.com). DNS CNAME must point to the FD endpoint hostname."
  type        = string
}

variable "keyvault_certificate_id" {
  description = "Versionless Key Vault certificate URL (e.g. https://<vault>.vault.azure.net/certificates/<name>). Cert must already exist in KV."
  type        = string
}

variable "enable_custom_domain" {
  description = "Whether to attach the wildcard custom domain (and its KV-backed certificate). Set false until the certificate in Key Vault contains the full chain (leaf + intermediate + root); routes serve via the default FD hostname while disabled."
  type        = bool
  default     = false
}

variable "waf_mode" {
  description = "WAF operating mode. Detection logs without blocking; Prevention blocks. Switch to Prevention before go-live."
  type        = string
  default     = "Prevention"
  validation {
    condition     = contains(["Detection", "Prevention"], var.waf_mode)
    error_message = "waf_mode must be Detection or Prevention."
  }
}

variable "tags" {
  type    = map(string)
  default = {}
}


# Add this new variable for multiple environments
variable "static_origins" {
  description = "Map of environment to blob storage origin. Key is env name (dev/qa/prod)."
  type = map(object({
    storage_account_id    = string
    storage_blob_hostname = string
    host_name             = string
  }))
  default = {}
}

# Map of custom domains per environment
# e.g. { "dev" = "dev.careforz.com", "qa" = "qa.careforz.com" }
variable "custom_domains" {
  description = "Map of environment name to custom domain hostname"
  type        = map(string)
  default     = {}
}

variable "shell_hostname" {
  description = "Shell app service hostname (e.g. app-carefronz-emr-dev-shell.azurewebsites.net)"
  type        = string
  default     = null
}

variable "abha_ui_hostname" {
  description = "Hostname of abdm-m1-ui app service for abha.careforz.com"
  type        = string
  default     = null
}


variable "qa_shell_hostname" {
  description = "QA Shell app service hostname"
  type        = string
  default     = null
}

variable "abha_qa_hostname" {
  description = "QA ABHA UI app service hostname for abha-qa.careforz.com"
  type        = string
  default     = null
}

variable "patient_dev_hostname" {
  description = "Patient portal dev static website hostname (e.g. cfpatientportaldev001.z29.web.core.windows.net)"
  type        = string
  default     = null
}

variable "patient_qa_hostname" {
  description = "Patient portal QA static website hostname (e.g. cfpatientportalqa001.z29.web.core.windows.net)"
  type        = string
  default     = null
}

variable "qa_storage_blob_hostname" {
  description = "QA Storage Account blob hostname (microfrontendbuildsqa.blob.core.windows.net)"
  type        = string
  default     = null
}