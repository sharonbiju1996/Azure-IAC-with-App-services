output "id" {
  description = "Azure resource ID, used as target for diagnostic_setting log_analytics_workspace_id."
  value       = azurerm_log_analytics_workspace.this.id
}

output "workspace_id" {
  description = "LAW customer ID (GUID), used by agents that write to the workspace."
  value       = azurerm_log_analytics_workspace.this.workspace_id
}

output "name" {
  value = azurerm_log_analytics_workspace.this.name
}

output "primary_shared_key" {
  description = "Primary shared key for workspace ingestion. Sensitive."
  value       = azurerm_log_analytics_workspace.this.primary_shared_key
  sensitive   = true
}
