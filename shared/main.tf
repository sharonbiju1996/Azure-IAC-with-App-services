data "azurerm_client_config" "current" {}

# =============================================================================
# Shared resource groups (rg-shared-sentinel, rg-shared-frontdoor)
# =============================================================================
module "shared_resource_groups" {
  source                  = "../modules/shared_resource_groups"
  location                = var.location
  create_management_locks = var.create_management_locks
  tags                    = var.tags
}

# =============================================================================
# Log Analytics + Application Insights (shared workspace)
# LAW + App Insights + Action Group go in rg-shared-sentinel.
# APIM and Front Door diagnostic settings are wired below as direct
# resources, after their modules — using count with the module outputs avoids
# the unknown-value problem that for_each hit when nested inside this module.
# =============================================================================
module "platform_monitoring" {
  source = "../modules/monitoring"

  resource_group_name = module.shared_resource_groups.resource_group_names["sentinel"]
  location            = var.location

  log_analytics_workspace_name = var.log_analytics_workspace_name
  app_insights_name            = var.app_insights_name
  log_retention_in_days        = var.log_retention_in_days
  alert_email                  = var.alert_email

  # Used only by frontdoor metric alerts (count-based, tolerates unknown).
  # The frontdoor diagnostic setting (for_each) is wired below as a direct
  # resource to avoid the unknown-value error.
  frontdoor_id = one(module.platform_frontdoor[*].frontdoor_id)

  frontdoor_alerts_enabled = alltrue([
    var.frontdoor_keyvault_id != null,
    var.frontdoor_keyvault_uri != null,
    var.frontdoor_storage_account_id != null,
    var.frontdoor_storage_blob_hostname != null,
  ])

  tags = merge(var.tags, {
    project     = "azure-platform"
    environment = var.environment
  })
}

# =============================================================================
# APIM — Developer SKU, no VNet integration. Public gateway, locked down at the
# edge by the global policy (X-Azure-FDID check) so only Front Door can reach it.
# =============================================================================
module "platform_apim" {
  source = "../modules/apim"

  name                = var.apim_name
  location            = var.location
  resource_group_name = module.shared_resource_groups.resource_group_names["sentinel"]

  sku_tier = var.apim_sku_tier

  publisher_email = var.apim_publisher_email
  publisher_name  = var.apim_publisher_name

  virtual_network_type = "None"

  apis = var.apim_apis

  jwt_tenant_id = var.apim_jwt_tenant_id
  jwt_client_id = var.apim_jwt_client_id

  enable_managed_identity = var.apim_enable_managed_identity

  tags = merge(var.tags, {
    project     = "azure-platform"
    environment = var.environment
  })
}

# =============================================================================
# Front Door Premium — WAF, custom domain, private-link origins.
# Requires upstream KV (for cert) + storage (for static origin).
# Skipped automatically until all four inputs are supplied.
# =============================================================================
module "platform_frontdoor" {
  source = "../modules/frontdoor"
  count = alltrue([
    var.frontdoor_keyvault_id != null,
    var.frontdoor_keyvault_uri != null,
    var.frontdoor_storage_account_id != null,
    var.frontdoor_storage_blob_hostname != null,
  ]) ? 1 : 0

  name                = var.frontdoor_name
  resource_group_name = module.shared_resource_groups.resource_group_names["frontdoor"]
  location            = var.location

  keyvault_id           = var.frontdoor_keyvault_id
  apim_id               = module.platform_apim.apim_id
  apim_gateway_url      = module.platform_apim.apim_gateway_url
  storage_account_id    = var.frontdoor_storage_account_id
  storage_blob_hostname = var.frontdoor_storage_blob_hostname

  enable_custom_domain    = var.frontdoor_enable_custom_domain
  custom_domain_host_name = var.custom_domain_host_name
  custom_domains          = var.frontdoor_custom_domains
  shell_hostname          = var.frontdoor_shell_hostname
  keyvault_certificate_id = "${var.frontdoor_keyvault_uri}certificates/${var.keyvault_certificate_name}"

  waf_mode         = var.waf_mode
  abha_ui_hostname = var.frontdoor_abha_ui_hostname
  qa_shell_hostname    = var.frontdoor_qa_shell_hostname
  abha_qa_hostname     = var.frontdoor_abha_qa_hostname
  patient_dev_hostname = var.frontdoor_patient_dev_hostname
  patient_qa_hostname  = var.frontdoor_patient_qa_hostname
  qa_storage_blob_hostname = var.frontdoor_qa_storage_blob_hostname

  tags = merge(var.tags, {
    project     = "azure-platform"
    environment = var.environment
  })
}

# =============================================================================
# Microsoft Defender for Cloud — subscription-wide.
# =============================================================================
module "platform_defender" {
  source = "../modules/defender"

  location            = var.location
  resource_group_name = module.shared_resource_groups.resource_group_names["sentinel"]

  log_analytics_workspace_id = module.platform_monitoring.law_id
  security_contact_email     = var.security_contact_email

  tags = merge(var.tags, {
    project     = "azure-platform"
    environment = var.environment
  })
}



module "platform_dns" {
  source = "../modules/azure_dns"

  zone_name           = "careforz.com"
  resource_group_name = module.shared_resource_groups.resource_group_names["sentinel"]
  frontdoor_hostname  = module.platform_frontdoor[0].frontdoor_endpoint_hostname

  entra_verification_txt = var.entra_verification_txt

  cname_records = {
    "dev" = {
      ttl    = 3600
      record = module.platform_frontdoor[0].frontdoor_endpoint_hostname
    }
    "qa" = {
      ttl    = 3600
      record = module.platform_frontdoor[0].frontdoor_endpoint_hostname
    }
    "www" = {
      ttl    = 3600
      record = module.platform_frontdoor[0].frontdoor_endpoint_hostname
    }
    "abha" = {
      ttl    = 3600
      record = module.platform_frontdoor[0].frontdoor_endpoint_hostname
    }

    "patient-dev" = {                                                    
    ttl    = 3600
    record = module.platform_frontdoor[0].frontdoor_endpoint_hostname
  }

   "patient-qa" = {
    ttl    = 3600
    record = module.platform_frontdoor[0].frontdoor_endpoint_hostname
  }
  "abha-qa" = {
    ttl    = 3600
    record = module.platform_frontdoor[0].frontdoor_endpoint_hostname
  }

  }

  tags = merge(var.tags, {
    project     = "azure-platform"
    environment = var.environment
  })
}

