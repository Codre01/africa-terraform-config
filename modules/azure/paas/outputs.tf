output "app_name" {
  description = "Name of the web app."
  value       = azurerm_linux_web_app.this.name
}

output "app_id" {
  description = "ID of the web app."
  value       = azurerm_linux_web_app.this.id
}

output "default_hostname" {
  description = "Default hostname of the web app (<name>.azurewebsites.net)."
  value       = azurerm_linux_web_app.this.default_hostname
}

output "identity_principal_id" {
  description = "Principal ID of the web app's system-assigned managed identity."
  value       = azurerm_linux_web_app.this.identity[0].principal_id
}

output "service_plan_id" {
  description = "ID of the App Service plan."
  value       = azurerm_service_plan.this.id
}

output "integration_subnet_id" {
  description = "ID of the delegated integration subnet."
  value       = azurerm_subnet.integration.id
}
