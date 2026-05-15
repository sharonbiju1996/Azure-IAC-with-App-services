# =============================================================================
# Front Door Premium profile
# =============================================================================
resource "azurerm_cdn_frontdoor_profile" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  sku_name            = "Premium_AzureFrontDoor"

  identity {
    type = "SystemAssigned"
  }

  tags = local.common_tags
}

resource "azurerm_cdn_frontdoor_endpoint" "this" {
  name                     = var.name
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.this.id

  tags = local.common_tags
}

# =============================================================================
# Custom domain: wildcard cert from Key Vault + domain registration
# =============================================================================
resource "azurerm_cdn_frontdoor_secret" "wildcard_cert" {
  count = var.enable_custom_domain ? 1 : 0

  name                     = "wildcard-cert"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.this.id

  secret {
    customer_certificate {
      key_vault_certificate_id = var.keyvault_certificate_id
    }
  }

  depends_on = [time_sleep.fd_kv_rbac_propagation]
}

resource "azurerm_cdn_frontdoor_custom_domain" "wildcard" {
  count = var.enable_custom_domain ? 1 : 0

  name                     = "wildcard-myh"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.this.id
  host_name                = var.custom_domain_host_name

  tls {
    certificate_type        = "CustomerCertificate"
    cdn_frontdoor_secret_id = azurerm_cdn_frontdoor_secret.wildcard_cert[0].id
    minimum_tls_version     = "TLS12"
  }
}

# =============================================================================
# RBAC: grant Front Door MI → Key Vault Secrets User (for SSL certs)
# =============================================================================
resource "azurerm_role_assignment" "fd_kv_secrets_user" {
  scope                = var.keyvault_id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_cdn_frontdoor_profile.this.identity[0].principal_id
}

resource "time_sleep" "fd_kv_rbac_propagation" {
  depends_on      = [azurerm_role_assignment.fd_kv_secrets_user]
  create_duration = "120s"
}

# =============================================================================
# Origin Group 1: APIM (API backend)
# =============================================================================
resource "azurerm_cdn_frontdoor_origin_group" "apim" {
  name                     = "apim-origin-group"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.this.id
  session_affinity_enabled = false

  load_balancing {
    sample_size                 = 4
    successful_samples_required = 3
  }

  health_probe {
    path                = "/status-0123456789abcdef"
    protocol            = "Https"
    interval_in_seconds = 30
    request_type        = "HEAD"
  }
}

resource "azurerm_cdn_frontdoor_origin" "apim" {
  name                          = "apim-origin"
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.apim.id
  enabled                       = true

  host_name          = local.apim_hostname
  origin_host_header = local.apim_hostname
  https_port         = 443
  priority           = 1
  weight             = 1000

  certificate_name_check_enabled = true
}

# =============================================================================
# Origin Group 2: Storage (static assets)
# =============================================================================
resource "azurerm_cdn_frontdoor_origin_group" "static" {
  name                     = "static-origin-group"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.this.id
  session_affinity_enabled = false

  load_balancing {
    sample_size                 = 4
    successful_samples_required = 3
  }

  health_probe {
    path                = "/static/"
    protocol            = "Https"
    interval_in_seconds = 30
    request_type        = "HEAD"
  }
}

resource "azurerm_cdn_frontdoor_origin" "static" {
  name                          = "static-origin"
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.static.id
  enabled                       = true

  host_name          = var.storage_blob_hostname
  origin_host_header = var.storage_blob_hostname
  https_port         = 443
  priority           = 1
  weight             = 1000

  certificate_name_check_enabled = true

  private_link {
    request_message        = "Front Door to Storage blob"
    target_type            = "blob"
    location               = var.location
    private_link_target_id = var.storage_account_id
  }
}

# =============================================================================
# Rule set: 7-day cache override for static route
# =============================================================================
resource "azurerm_cdn_frontdoor_rule_set" "static_cache" {
  name                     = "staticcache"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.this.id
}

resource "azurerm_cdn_frontdoor_rule" "cache_7d" {
  name                      = "cache7days"
  cdn_frontdoor_rule_set_id = azurerm_cdn_frontdoor_rule_set.static_cache.id
  order                     = 1

  actions {
    route_configuration_override_action {
      cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.static.id
      forwarding_protocol           = "MatchRequest"
      cache_behavior                = "OverrideAlways"
      cache_duration                = "7.00:00:00"
      query_string_caching_behavior = "IgnoreQueryString"
      compression_enabled           = true
    }
  }

  depends_on = [azurerm_cdn_frontdoor_origin_group.static, azurerm_cdn_frontdoor_origin.static]
}

# =============================================================================
# Routes
# =============================================================================
# /api/* hits APIM; everything else falls through to the static SPA build in
# blob storage. Front Door evaluates the more-specific pattern first, so
# /api/* wins over the catch-all.
resource "azurerm_cdn_frontdoor_route" "apim" {
  name                          = "apim-route"
  cdn_frontdoor_endpoint_id     = azurerm_cdn_frontdoor_endpoint.this.id
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.apim.id
  cdn_frontdoor_origin_ids      = [azurerm_cdn_frontdoor_origin.apim.id]

  cdn_frontdoor_custom_domain_ids = azurerm_cdn_frontdoor_custom_domain.wildcard[*].id

  supported_protocols    = ["Http", "Https"]
  https_redirect_enabled = true
  patterns_to_match      = ["/api/*"]
  forwarding_protocol    = "HttpsOnly"

  # No cache block — caching disabled for API traffic.
}

resource "azurerm_cdn_frontdoor_route" "static" {
  name                          = "static-route"
  cdn_frontdoor_endpoint_id     = azurerm_cdn_frontdoor_endpoint.this.id
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.static.id
  cdn_frontdoor_origin_ids      = [azurerm_cdn_frontdoor_origin.static.id]

  cdn_frontdoor_custom_domain_ids = azurerm_cdn_frontdoor_custom_domain.wildcard[*].id

  supported_protocols    = ["Http", "Https"]
  https_redirect_enabled = true
  patterns_to_match      = ["/*"]
  forwarding_protocol    = "HttpsOnly"

  cache {
    query_string_caching_behavior = "IgnoreQueryString"
    compression_enabled           = true
    content_types_to_compress     = local.compressed_content_types
  }

  cdn_frontdoor_rule_set_ids = [azurerm_cdn_frontdoor_rule_set.static_cache.id]
}

# =============================================================================
# WAF Policy: Prevention mode with DefaultRuleSet 2.1 + BotManager 1.0
# =============================================================================
resource "azurerm_cdn_frontdoor_firewall_policy" "this" {
  name                              = local.waf_policy_name
  resource_group_name               = var.resource_group_name
  sku_name                          = azurerm_cdn_frontdoor_profile.this.sku_name
  mode                              = var.waf_mode
  enabled                           = true
  custom_block_response_status_code = 403

  managed_rule {
    type    = "Microsoft_DefaultRuleSet"
    version = "2.1"
    action  = "Block"
  }

  managed_rule {
    type    = "Microsoft_BotManagerRuleSet"
    version = "1.0"
    action  = "Block"
  }

  tags = local.common_tags
}

# Link WAF to both default endpoint and custom domain — all patterns.
resource "azurerm_cdn_frontdoor_security_policy" "this" {
  name                     = "waf-security"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.this.id

  security_policies {
    firewall {
      cdn_frontdoor_firewall_policy_id = azurerm_cdn_frontdoor_firewall_policy.this.id
      association {
        domain {
          cdn_frontdoor_domain_id = azurerm_cdn_frontdoor_endpoint.this.id
        }
        dynamic "domain" {
          for_each = azurerm_cdn_frontdoor_custom_domain.wildcard[*].id
          content {
            cdn_frontdoor_domain_id = domain.value
          }
        }
        patterns_to_match = ["/*"]
      }
    }
  }
}
