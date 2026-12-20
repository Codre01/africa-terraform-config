output "cluster_name" {
  description = "EKS cluster name."
  value       = module.kubernetes.cluster_name
}

output "cluster_endpoint" {
  description = "EKS cluster API endpoint."
  value       = module.kubernetes.cluster_endpoint
}

output "update_kubeconfig_command" {
  description = "Command to configure kubectl for this cluster."
  value       = "aws eks update-kubeconfig --region ${var.region} --name ${module.kubernetes.cluster_name}"
}

output "node_role_arn" {
  description = "IAM role ARN used by the worker nodes."
  value       = module.kubernetes.node_role_arn
}

output "oidc_provider_arn" {
  description = "OIDC provider ARN for IRSA (IAM roles for service accounts)."
  value       = module.kubernetes.oidc_provider_arn
}
