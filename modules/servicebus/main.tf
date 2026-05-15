resource "azurerm_servicebus_namespace" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = var.sku
  capacity            = var.sku == "Premium" ? var.capacity : 0

  # Private-only posture is only meaningful on Premium (the only SKU that
  # supports private endpoints). Standard/Basic must remain publicly reachable
  # since there is no alternate network path.
  public_network_access_enabled = var.sku == "Premium" ? false : true

  tags = local.common_tags
}

resource "azurerm_servicebus_topic" "this" {
  for_each = local.topics_subscriptions

  name         = each.key
  namespace_id = azurerm_servicebus_namespace.this.id

  max_size_in_megabytes = var.max_size_in_megabytes
  default_message_ttl   = var.default_message_ttl
  # auto_delete_on_idle intentionally omitted -> defaults to "never".
}

resource "azurerm_servicebus_subscription" "this" {
  for_each = local.subscriptions_flat

  name     = each.value.subscription_name
  topic_id = azurerm_servicebus_topic.this[each.value.topic_key].id

  max_delivery_count                   = var.max_delivery_count
  dead_lettering_on_message_expiration = true
  default_message_ttl                  = var.default_message_ttl
  # auto_delete_on_idle intentionally omitted -> defaults to "never".
}
