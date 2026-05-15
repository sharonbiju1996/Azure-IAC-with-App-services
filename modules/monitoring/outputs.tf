output "law_id" {
  description = "Log Analytics Workspace resource ID."
  value       = azurerm_log_analytics_workspace.this.id
}

output "law_workspace_id" {
  description = "Log Analytics Workspace customer ID (GUID)."
  value       = azurerm_log_analytics_workspace.this.workspace_id
}

output "app_insights_id" {
  description = "Application Insights resource ID."
  value       = azurerm_application_insights.this.id
}

output "app_insights_connection_string" {
  description = "Application Insights connection string for SDK instrumentation."
  value       = azurerm_application_insights.this.connection_string
  sensitive   = true
}

output "instrumentation_key" {
  description = "Application Insights instrumentation key (legacy, prefer connection_string)."
  value       = azurerm_application_insights.this.instrumentation_key
  sensitive   = true
}
