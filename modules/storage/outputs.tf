output "storage_account_id" {
  value = azurerm_storage_account.this.id
}

output "storage_account_name" {
  value = azurerm_storage_account.this.name
}

output "blob_endpoint" {
  value = azurerm_storage_account.this.primary_blob_endpoint
}

output "static_web_endpoint" {
  description = "Primary static website endpoint. Served from the auto-created $web container when static_website is enabled."
  value       = azurerm_storage_account.this.primary_web_endpoint
}

output "patientdocuments_container_name" {
  value = azurerm_storage_container.patientdocuments.name
}

output "patientdocuments_container_id" {
  description = "ARM-style scope ID for the patientdocuments container, suitable for role assignments."
  value       = "${azurerm_storage_account.this.id}/blobServices/default/containers/${azurerm_storage_container.patientdocuments.name}"
}

output "storage_blob_hostname" {
  description = "Blob endpoint hostname (no protocol). Used by Front Door as origin host."
  value       = "${azurerm_storage_account.this.name}.blob.core.windows.net"
}

output "static_container_name" {
  value = azurerm_storage_container.static.name
}

output "data_storage_account_id" {
  value = azurerm_storage_account.data.id
}

output "data_storage_account_name" {
  value = azurerm_storage_account.data.name
}

output "data_blob_endpoint" {
  value = azurerm_storage_account.data.primary_blob_endpoint
}

output "data_patientdocuments_container_name" {
  value = azurerm_storage_container.data_patientdocuments.name
}

output "data_patientdocuments_container_id" {
  description = "ARM-style scope ID for the data account's patientdocuments container."
  value       = "${azurerm_storage_account.data.id}/blobServices/default/containers/${azurerm_storage_container.data_patientdocuments.name}"
}

output "data_fhir_patient_documents_container_name" {
  value = azurerm_storage_container.data_fhir_patient_documents.name
}

output "data_fhir_patient_documents_container_id" {
  description = "ARM-style scope ID for the fhir-patient-documents container."
  value       = "${azurerm_storage_account.data.id}/blobServices/default/containers/${azurerm_storage_container.data_fhir_patient_documents.name}"
}
