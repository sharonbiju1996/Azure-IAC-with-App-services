# -----------------------------------------------------------------------------
# Storage: file-management service gets Blob Data Contributor on the
# patientdocuments container only (not the whole storage account).
# -----------------------------------------------------------------------------
resource "azurerm_role_assignment" "file_management_patientdocuments" {
  scope                = var.patientdocuments_container_id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = var.app_service_principal_ids["file-management"]
}

# -----------------------------------------------------------------------------
# Key Vault: all 16 services get Secrets User at vault scope so they can
# read secrets at runtime via managed identity.
# -----------------------------------------------------------------------------
resource "azurerm_role_assignment" "kv_secrets_user" {
  for_each = var.app_service_principal_ids

  scope                = var.keyvault_id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = each.value
}

# -----------------------------------------------------------------------------
# Service Bus: all 16 services get Data Sender at namespace scope — any
# service may publish to any topic.
# -----------------------------------------------------------------------------
resource "azurerm_role_assignment" "sb_sender" {
  for_each = var.app_service_principal_ids

  scope                = var.servicebus_id
  role_definition_name = "Azure Service Bus Data Sender"
  principal_id         = each.value
}

# -----------------------------------------------------------------------------
# Service Bus: per-service Receiver grants at topic scope. Each service only
# gets receiver on the topics it actually consumes from — no namespace-wide
# receive for anyone (except audit-service which naturally spans all topics).
# -----------------------------------------------------------------------------
resource "azurerm_role_assignment" "sb_receiver" {
  for_each = local.receiver_assignments

  scope                = var.servicebus_topic_ids[each.value.topic_key]
  role_definition_name = "Azure Service Bus Data Receiver"
  principal_id         = var.app_service_principal_ids[each.value.service_key]
}

# -----------------------------------------------------------------------------
# ACR: python-ai gets AcrPull so it can pull docker images via managed identity
# -----------------------------------------------------------------------------
resource "azurerm_role_assignment" "acr_pull" {
  scope                = var.acr_id
  role_definition_name = "AcrPull"
  principal_id         = var.app_service_principal_ids["python-ai"]
}
