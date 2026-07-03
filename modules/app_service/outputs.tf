output "app_service_plan_id" {
  value = azurerm_service_plan.this.id
}

output "app_service_ids" {
  description = "Map of service key -> linux web app resource ID."
  value = {
    for k, v in azurerm_linux_web_app.this : k => v.id
  }
}

output "app_service_principal_ids" {
  description = "Map of service key -> system-assigned managed identity principal ID. Use these for RBAC role assignments on KV/Storage/SB/etc."
  value = {
    for k, v in azurerm_linux_web_app.this : k => v.identity[0].principal_id
  }
}

output "app_service_hostnames" {
  description = "Map of service key -> default azurewebsites.net hostname."
  value = {
    for k, v in azurerm_linux_web_app.this : k => v.default_hostname
  }
}

output "deployment_slot_ids" {
  description = "Map of service key -> staging slot resource ID. Empty unless enable_deployment_slots = true."
  value = {
    for k, v in azurerm_linux_web_app_slot.staging : k => v.id
  }
}

output "shell_hostname" {
  value = azurerm_windows_web_app.shell.default_hostname
}

output "shell_principal_id" {
  value = azurerm_windows_web_app.shell.identity[0].principal_id
}
