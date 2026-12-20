output "resource_group_name" {
  description = "Resource group name — use as `resource_group_name` in backend.hcl."
  value       = azurerm_resource_group.state.name
}

output "storage_account_name" {
  description = "Storage account name — use as `storage_account_name` in backend.hcl."
  value       = azurerm_storage_account.state.name
}

output "container_name" {
  description = "Container name — use as `container_name` in backend.hcl."
  value       = azurerm_storage_container.state.name
}

output "backend_hcl_example" {
  description = "Copy-paste backend configuration for a stack."
  value       = <<-EOT
    resource_group_name  = "${azurerm_resource_group.state.name}"
    storage_account_name = "${azurerm_storage_account.state.name}"
    container_name       = "${azurerm_storage_container.state.name}"
    key                  = "<stack>/<env>/terraform.tfstate"
  EOT
}
