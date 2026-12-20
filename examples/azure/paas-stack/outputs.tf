output "app_url" {
  description = "URL of the web app."
  value       = "https://${module.paas.default_hostname}"
}

output "app_identity_principal_id" {
  description = "Principal ID of the app's system-assigned managed identity — use it for RBAC assignments (e.g. Storage Blob Data Contributor on the uploads account)."
  value       = module.paas.identity_principal_id
}

output "storage_account_name" {
  description = "Name of the private uploads storage account."
  value       = module.storage.storage_account_name
}

output "storage_blob_endpoint" {
  description = "Blob endpoint of the storage account (resolves to the private endpoint inside the VNet)."
  value       = module.storage.primary_blob_endpoint
}
