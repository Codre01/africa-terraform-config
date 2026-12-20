output "cluster_name" {
  description = "AKS cluster name."
  value       = module.kubernetes.cluster_name
}

output "get_credentials_command" {
  description = "Command to configure kubectl for this cluster."
  value       = "az aks get-credentials --resource-group ${module.network.resource_group_name} --name ${module.kubernetes.cluster_name}"
}

output "oidc_issuer_url" {
  description = "OIDC issuer URL for workload identity federation."
  value       = module.kubernetes.oidc_issuer_url
}

output "log_analytics_workspace_name" {
  description = "Log Analytics workspace receiving cluster logs."
  value       = module.monitoring.workspace_name
}
