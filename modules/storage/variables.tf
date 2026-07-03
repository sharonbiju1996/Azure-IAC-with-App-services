variable "name" {
  description = "Frontend storage account name. Globally unique, 3-24 chars, lowercase alphanumeric only."
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.name))
    error_message = "Storage account name must be 3-24 chars, lowercase letters and digits only."
  }
}

variable "data_storage_account_name" {
  type        = string
  description = "Storage account for patient data"
  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.data_storage_account_name))
    error_message = "Storage account name must be 3-24 chars, lowercase letters and digits only."
  }
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  description = "RG that will hold the storage account (typically the data RG)."
  type        = string
}

variable "account_replication_type" {
  description = "Replication type. LRS for dev; ZRS/GZRS recommended for prod."
  type        = string
  default     = "LRS"
}

variable "patientdocuments_container_name" {
  type    = string
  default = "patientdocuments"
}

variable "static_container_name" {
  type    = string
  default = "static"
}

variable "soft_delete_retention_days" {
  type    = number
  default = 7
  validation {
    condition     = var.soft_delete_retention_days >= 1 && var.soft_delete_retention_days <= 365
    error_message = "soft_delete_retention_days must be between 1 and 365."
  }
}

variable "data_account_replication_type" {
  description = "Replication type for the data storage account. LRS for dev/qa; ZRS for prod (HIPAA)."
  type        = string
  default     = "LRS"
  validation {
    condition     = contains(["LRS", "ZRS", "GRS", "RAGRS", "GZRS", "RAGZRS"], var.data_account_replication_type)
    error_message = "data_account_replication_type must be a valid Azure Storage replication type."
  }
}

variable "data_soft_delete_retention_days" {
  description = "Soft-delete retention (blobs and containers) on the data account. 7 for dev/qa; 30 for prod."
  type        = number
  default     = 7
  validation {
    condition     = var.data_soft_delete_retention_days >= 1 && var.data_soft_delete_retention_days <= 365
    error_message = "data_soft_delete_retention_days must be between 1 and 365."
  }
}

variable "data_versioning_enabled" {
  description = "Enable blob versioning on the data account. Required in prod for HIPAA settings."
  type        = bool
  default     = false
}

variable "data_patientdocuments_container_name" {
  type    = string
  default = "patientdocuments"
}

variable "data_fhir_patient_documents_container_name" {
  type    = string
  default = "fhir-patient-documents"
}

variable "static_website_index_document" {
  type    = string
  default = "index.html"
}

variable "static_website_error_404_document" {
  description = "404 fallback. For SPAs this is typically index.html so client-side routes resolve."
  type        = string
  default     = "index.html"
}

variable "frontend_public_network_access_enabled" {
  description = "Public network access on the frontend storage account. true in dev so the static-website endpoint is reachable from the developer IP; false in qa/prod."
  type        = bool
  default     = false
}

variable "frontend_allow_nested_items_to_be_public" {
  description = "Whether containers/blobs in the frontend storage account may be set to anonymous-public. true in dev for the static-website container; false in qa/prod."
  type        = bool
  default     = false
}

variable "devops_principal_object_id" {
  description = "Object ID of the DevOps/Terraform pipeline identity granted Storage Blob Data Contributor on both storage accounts so container creation works under default_to_oauth_authentication."
  type        = string
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "patient_portal_storage_account_name" {
  description = "Name of the patient upload portal storage account"
  type        = string
  default     = "cfpatientportaldev001"
}
