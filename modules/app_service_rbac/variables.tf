variable "app_service_principal_ids" {
  description = "Map of service key -> managed identity principal ID, from platform_app_service."
  type        = map(string)
}

variable "keyvault_id" {
  type = string
}

variable "patientdocuments_container_id" {
  description = "ARM scope ID for the patientdocuments blob container."
  type        = string
}

variable "servicebus_id" {
  description = "Resource ID of the Service Bus namespace (used for namespace-scope Sender grants)."
  type        = string
}

variable "servicebus_topic_ids" {
  description = "Map of topic key -> topic resource ID, from platform_servicebus.topic_ids."
  type        = map(string)
}

variable "acr_id" {
  description = "Resource ID of the Azure Container Registry"
  type        = string
  default     = null
}
