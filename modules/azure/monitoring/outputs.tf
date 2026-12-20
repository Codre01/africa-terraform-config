output "workspace_id" {
  description = "GUID of the Log Analytics workspace (used by monitoring agents and the AKS monitoring addon)."
  value       = azurerm_log_analytics_workspace.this.workspace_id
}

output "workspace_resource_id" {
  description = "Resource ID of the Log Analytics workspace (used by diagnostic settings and the AKS module's log_analytics_workspace_id input)."
  value       = azurerm_log_analytics_workspace.this.id
}

output "workspace_name" {
  description = "Name of the Log Analytics workspace."
  value       = azurerm_log_analytics_workspace.this.name
}

output "primary_shared_key" {
  description = "Primary shared key of the workspace, for legacy agents."
  value       = azurerm_log_analytics_workspace.this.primary_shared_key
  sensitive   = true
}

output "activity_log_setting_id" {
  description = "ID of the Activity Log diagnostic setting, or null when enable_activity_log is false."
  value       = try(azurerm_monitor_diagnostic_setting.activity_log[0].id, null)
}

output "defender_enabled" {
  description = "Whether Defender for Cloud plans are enabled."
  value       = var.enable_defender
}
