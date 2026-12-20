output "storage_account_id" {
  description = "ID of the storage account."
  value       = azurerm_storage_account.this.id
}

output "storage_account_name" {
  description = "Name of the storage account."
  value       = azurerm_storage_account.this.name
}

output "primary_blob_endpoint" {
  description = "Blob service endpoint URL, for application configuration."
  value       = azurerm_storage_account.this.primary_blob_endpoint
}

output "private_endpoint_id" {
  description = "ID of the blob private endpoint, or null when enable_private_endpoint is false."
  value       = var.enable_private_endpoint ? azurerm_private_endpoint.this[0].id : null
}
