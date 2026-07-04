# -----------------------------------------------------------------------------
# APIM instance
# -----------------------------------------------------------------------------
resource "azurerm_api_management" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  publisher_email     = var.publisher_email
  publisher_name      = var.publisher_name
  sku_name            = "${var.sku_tier}_${var.sku_capacity}"
  min_api_version     = "2019-12-01"

  virtual_network_type = var.virtual_network_type

  dynamic "virtual_network_configuration" {
    for_each = var.subnet_id != null ? [1] : []
    content {
      subnet_id = var.subnet_id
    }
  }

  dynamic "identity" {
    for_each = var.enable_managed_identity ? [1] : []
    content {
      type = "SystemAssigned"
    }
  }

  tags = local.common_tags

  lifecycle {
    prevent_destroy = true
    ignore_changes  = all
  }
}

# -----------------------------------------------------------------------------
# APIs: one per entry in var.apis. Use the map key as the APIM api_id so
# Terraform addresses (and APIM resource IDs) are stable across edits.
# -----------------------------------------------------------------------------
resource "azurerm_api_management_api" "this" {
  for_each = var.apis

  name                = each.key
  api_management_name = azurerm_api_management.this.name
  resource_group_name = var.resource_group_name
  revision            = "1"
  display_name        = each.value.display_name
  path                = each.value.path
  protocols           = each.value.protocols
  service_url         = "https://${each.value.backend_hostname}"

  subscription_required = false
}

# Catch-all operations per API: one operation per HTTP method, each with
# url_template="/*" so any sub-path forwards to the backend unchanged.
# APIM does not match method="*" at runtime (returns 404), so the wildcard
# is expanded into explicit per-method operations via flatten().
resource "azurerm_api_management_api_operation" "all" {
  for_each = {
    for pair in flatten([
      for api_key in keys(var.apis) : [
        for method in var.api_operation_methods : {
          api_key = api_key
          method  = method
        }
      ]
    ]) : "${pair.api_key}::${pair.method}" => pair
  }

  operation_id        = "all-${lower(each.value.method)}"
  api_name            = azurerm_api_management_api.this[each.value.api_key].name
  api_management_name = azurerm_api_management.this.name
  resource_group_name = var.resource_group_name

  display_name = "All ${each.value.method}"
  method       = each.value.method
  url_template = "/{*path}"

  template_parameter {
    name     = "path"
    type     = "string"
    required = true
  }
}

# 'unlimited' product. Some APIM SKUs (Consumption, v2) don't create defaults,
# so we declare it explicitly and link APIs to it.
resource "azurerm_api_management_product" "unlimited" {
  product_id            = "unlimited"
  api_management_name   = azurerm_api_management.this.name
  resource_group_name   = var.resource_group_name
  display_name          = "Unlimited"
  subscription_required = true
  approval_required     = false
  published             = true
}

resource "azurerm_api_management_product_api" "unlimited" {
  for_each = var.apis

  api_name            = azurerm_api_management_api.this[each.key].name
  product_id          = azurerm_api_management_product.unlimited.product_id
  api_management_name = azurerm_api_management.this.name
  resource_group_name = var.resource_group_name
}

# Per-API policy: CORS for every API; JWT validation toggled per entry
# (off for the login/auth entry point, on for everything else).
resource "azurerm_api_management_api_policy" "this" {
  for_each = var.apis

  api_name            = azurerm_api_management_api.this[each.key].name
  api_management_name = azurerm_api_management.this.name
  resource_group_name = var.resource_group_name

  xml_content = templatefile("${path.module}/policies/api.xml.tftpl", {
    cors_allowed_origins = var.cors_allowed_origins
    cors_allowed_methods = var.cors_allowed_methods
    cors_allowed_headers = var.cors_allowed_headers
    jwt_required         = each.value.jwt_required
    jwt_tenant_id        = each.value.jwt_tenant_id != null ? each.value.jwt_tenant_id : var.jwt_tenant_id
    jwt_client_id        = each.value.jwt_client_id != null ? each.value.jwt_client_id : var.jwt_client_id
  })
}
