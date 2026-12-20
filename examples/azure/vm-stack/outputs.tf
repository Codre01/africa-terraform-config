output "app_url" {
  description = "URL of the application load balancer."
  value       = "http://${module.compute.lb_public_ip_address}"
}

output "db_fqdn" {
  description = "Private FQDN of the PostgreSQL flexible server (resolvable inside the VNet only)."
  value       = module.database.fqdn
}

output "db_private_access" {
  description = "Whether the database is private-access only."
  value       = module.database.private_access
}

output "log_analytics_workspace_name" {
  description = "Name of the Log Analytics workspace for this stack."
  value       = module.monitoring.workspace_name
}

output "vmss_identity_principal_id" {
  description = "Principal ID of the scale set's managed identity — use it for RBAC assignments (e.g. Key Vault access)."
  value       = module.compute.vmss_identity_principal_id
}
