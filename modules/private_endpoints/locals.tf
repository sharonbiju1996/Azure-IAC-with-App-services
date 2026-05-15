locals {
  common_tags = merge(var.tags, {
    managed_by = "terraform"
    module     = "private_endpoints"
  })

  # One private DNS zone per subresource family. Always created so the
  # infrastructure is in place before the underlying services exist.
  dns_zones = {
    keyvault   = "privatelink.vaultcore.azure.net"
    blob       = "privatelink.blob.core.windows.net"
    servicebus = "privatelink.servicebus.windows.net"
    appservice = "privatelink.azurewebsites.net"
    redis      = "privatelink.redis.cache.windows.net"
  }

  # Candidate PE definitions. Each entry becomes a real PE only if its
  # target_id is non-null — so the caller can wire services incrementally.
  all_pes = {
    keyvault = {
      target_id    = var.keyvault_id
      subresource  = "vault"
      dns_zone_key = "keyvault"
    }
    storage = {
      target_id    = var.storage_account_id
      subresource  = "blob"
      dns_zone_key = "blob"
    }
    servicebus = {
      target_id    = var.servicebus_id
      subresource  = "namespace"
      dns_zone_key = "servicebus"
    }
    appservice = {
      target_id    = var.app_service_id
      subresource  = "sites"
      dns_zone_key = "appservice"
    }
    redis = {
      target_id    = var.redis_id
      subresource  = "redisCache"
      dns_zone_key = "redis"
    }
  }

  enabled_pes = {
    for k, v in local.all_pes : k => v if v.target_id != null
  }
}
