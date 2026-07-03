resource "azurerm_role_assignment" "terraform_blob" {
  scope                = azurerm_storage_account.this.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = var.devops_principal_object_id
}

resource "azurerm_storage_account" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name

  account_tier             = "Standard"
  account_replication_type = var.account_replication_type
  account_kind             = "StorageV2"

  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  shared_access_key_enabled       = true
  default_to_oauth_authentication = true

  public_network_access_enabled   = var.frontend_public_network_access_enabled
  allow_nested_items_to_be_public = var.frontend_allow_nested_items_to_be_public

  blob_properties {
    versioning_enabled = true

    delete_retention_policy {
      days = var.soft_delete_retention_days
    }

    container_delete_retention_policy {
      days = var.soft_delete_retention_days
    }

    cors_rule {
      allowed_headers    = ["*"]
      allowed_methods    = ["GET", "HEAD", "OPTIONS"]
      allowed_origins    = ["*"]
      exposed_headers    = ["*"]
      max_age_in_seconds = 3600
    }
  }

  static_website {
    index_document     = var.static_website_index_document
    error_404_document = var.static_website_error_404_document
  }

  tags = local.common_tags
}

resource "azurerm_storage_container" "patientdocuments" {
  name                  = var.patientdocuments_container_name
  storage_account_id    = azurerm_storage_account.this.id
  container_access_type = "private"

  depends_on = [azurerm_role_assignment.terraform_blob]
}

resource "azurerm_storage_container" "static" {
  name                  = var.static_container_name
  storage_account_id    = azurerm_storage_account.this.id
  container_access_type = "private"

  depends_on = [azurerm_role_assignment.terraform_blob]
}

# ---------------------------------------------------------------------------
# Storage account 2 — patient data. Per-env: dev/qa use LRS + 7d soft delete;
# prod uses ZRS + 30d soft delete + versioning for HIPAA.
# ---------------------------------------------------------------------------
resource "azurerm_storage_account" "data" {
  name                = var.data_storage_account_name
  location            = var.location
  resource_group_name = var.resource_group_name

  account_tier             = "Standard"
  account_replication_type = var.data_account_replication_type
  account_kind             = "StorageV2"

  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  shared_access_key_enabled       = true
  default_to_oauth_authentication = true

  public_network_access_enabled   = false
  allow_nested_items_to_be_public = false

  blob_properties {
    versioning_enabled = var.data_versioning_enabled

    delete_retention_policy {
      days = var.data_soft_delete_retention_days
    }

    container_delete_retention_policy {
      days = var.data_soft_delete_retention_days
    }
  }

  tags = local.common_tags
}

resource "azurerm_role_assignment" "terraform_blob_data" {
  scope                = azurerm_storage_account.data.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = var.devops_principal_object_id
}

resource "azurerm_storage_container" "data_patientdocuments" {
  name                  = var.data_patientdocuments_container_name
  storage_account_id    = azurerm_storage_account.data.id
  container_access_type = "private"

  depends_on = [azurerm_role_assignment.terraform_blob_data]
}

resource "azurerm_storage_container" "data_fhir_patient_documents" {
  name                  = var.data_fhir_patient_documents_container_name
  storage_account_id    = azurerm_storage_account.data.id
  container_access_type = "private"

  depends_on = [azurerm_role_assignment.terraform_blob_data]
}

resource "azurerm_storage_account" "patient_portal" {
  name                     = var.patient_portal_storage_account_name
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = var.account_replication_type
  account_kind             = "StorageV2"

  static_website {
    index_document     = "index.html"
    error_404_document = "index.html"
  }

  tags = local.common_tags
}
