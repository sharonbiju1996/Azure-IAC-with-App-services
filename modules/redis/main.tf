resource "azurerm_redis_cache" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name

  sku_name = var.sku_name
  family   = var.family
  capacity = var.capacity

  redis_version        = var.redis_version
  minimum_tls_version  = "1.2"
  non_ssl_port_enabled = false

  # Private-only posture is only meaningful on Premium (the only SKU that
  # supports private endpoints). Basic/Standard must stay publicly reachable
  # because they have no alternate network path — clients use access keys
  # over TLS 1.2 on 6380.
  public_network_access_enabled = var.sku_name == "Premium" ? false : true

  tags = local.common_tags
}
