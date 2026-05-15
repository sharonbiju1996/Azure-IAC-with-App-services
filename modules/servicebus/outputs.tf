output "servicebus_id" {
  value = azurerm_servicebus_namespace.this.id
}

output "servicebus_namespace_name" {
  value = azurerm_servicebus_namespace.this.name
}

output "servicebus_endpoint" {
  description = "Service Bus namespace endpoint URL (sb://<name>.servicebus.windows.net/)."
  value       = azurerm_servicebus_namespace.this.endpoint
}

output "topic_ids" {
  value = {
    for k, v in azurerm_servicebus_topic.this : k => v.id
  }
}

output "subscription_ids" {
  value = {
    for k, v in azurerm_servicebus_subscription.this : k => v.id
  }
}
