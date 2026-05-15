# ---------------------------------------------------------------------------
# Networking
# ---------------------------------------------------------------------------
output "vnet_name" {
  value = module.platform_vnet.vnet_name
}

output "vnet_id" {
  value = module.platform_vnet.vnet_id
}

output "subnet_ids" {
  value = module.platform_vnet.subnet_ids
}

output "firewall_private_ip" {
  value = one(module.platform_firewall[*].firewall_private_ip)
}

output "firewall_public_ip" {
  value = one(module.platform_firewall[*].firewall_public_ip)
}

# ---------------------------------------------------------------------------
# Security
# ---------------------------------------------------------------------------
output "keyvault_id" {
  value = module.platform_keyvault.keyvault_id
}

output "keyvault_uri" {
  value = module.platform_keyvault.keyvault_uri
}

# ---------------------------------------------------------------------------
# Storage
# ---------------------------------------------------------------------------
output "storage_account_id" {
  value = module.platform_storage.storage_account_id
}

output "blob_endpoint" {
  value = module.platform_storage.blob_endpoint
}

output "static_web_endpoint" {
  value = module.platform_storage.static_web_endpoint
}

output "patientdocuments_container_name" {
  value = module.platform_storage.patientdocuments_container_name
}

output "static_container_name" {
  value = module.platform_storage.static_container_name
}

# ---------------------------------------------------------------------------
# Service Bus
# ---------------------------------------------------------------------------
output "servicebus_id" {
  value = module.platform_servicebus.servicebus_id
}

output "servicebus_namespace_name" {
  value = module.platform_servicebus.servicebus_namespace_name
}

output "servicebus_endpoint" {
  value = module.platform_servicebus.servicebus_endpoint
}

# ---------------------------------------------------------------------------
# PostgreSQL
# ---------------------------------------------------------------------------
output "postgresql_id" {
  value = module.platform_postgresql.postgresql_id
}

output "postgresql_fqdn" {
  value = module.platform_postgresql.postgresql_fqdn
}

output "postgresql_server_name" {
  value = module.platform_postgresql.postgresql_server_name
}

# ---------------------------------------------------------------------------
# Redis
# ---------------------------------------------------------------------------
output "redis_id" {
  value = module.platform_redis.redis_id
}

output "redis_hostname" {
  value = module.platform_redis.redis_hostname
}

output "redis_ssl_port" {
  value = module.platform_redis.redis_ssl_port
}

output "redis_primary_access_key" {
  value     = module.platform_redis.redis_primary_access_key
  sensitive = true
}

# ---------------------------------------------------------------------------
# App Service
# ---------------------------------------------------------------------------
output "app_service_plan_id" {
  value = module.platform_app_service.app_service_plan_id
}

output "app_service_ids" {
  value = module.platform_app_service.app_service_ids
}

output "app_service_principal_ids" {
  value = module.platform_app_service.app_service_principal_ids
}

output "app_service_hostnames" {
  value = module.platform_app_service.app_service_hostnames
}

# ---------------------------------------------------------------------------
# Monitoring (conditional)
# ---------------------------------------------------------------------------
output "law_id" {
  value = one(module.platform_monitoring[*].law_id)
}

output "law_workspace_id" {
  value = one(module.platform_monitoring[*].law_workspace_id)
}

output "app_insights_id" {
  value = one(module.platform_monitoring[*].app_insights_id)
}

output "app_insights_connection_string" {
  value     = one(module.platform_monitoring[*].app_insights_connection_string)
  sensitive = true
}

output "instrumentation_key" {
  value     = one(module.platform_monitoring[*].instrumentation_key)
  sensitive = true
}

# ---------------------------------------------------------------------------
# Azure Policy
# ---------------------------------------------------------------------------
output "policy_assignment_ids" {
  value = module.platform_policy.policy_assignment_ids
}

# ---------------------------------------------------------------------------
# Private Endpoints (conditional)
# ---------------------------------------------------------------------------
output "private_endpoint_ids" {
  value = one(module.platform_private_endpoints[*].private_endpoint_ids)
}

output "private_endpoint_ips" {
  value = one(module.platform_private_endpoints[*].private_endpoint_ips)
}

output "private_dns_zone_ids" {
  value = one(module.platform_private_endpoints[*].private_dns_zone_ids)
}
