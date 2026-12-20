output "lb_public_ip_address" {
  description = "Public IP address of the load balancer. Point your users (or a DNS record) here."
  value       = azurerm_public_ip.lb.ip_address
}

output "lb_id" {
  description = "ID of the load balancer."
  value       = azurerm_lb.this.id
}

output "public_ip_id" {
  description = "ID of the load balancer public IP."
  value       = azurerm_public_ip.lb.id
}

output "vmss_id" {
  description = "ID of the virtual machine scale set."
  value       = azurerm_linux_virtual_machine_scale_set.this.id
}

output "vmss_name" {
  description = "Name of the virtual machine scale set."
  value       = azurerm_linux_virtual_machine_scale_set.this.name
}

output "vmss_identity_principal_id" {
  description = "Principal ID of the scale set's system-assigned managed identity."
  value       = azurerm_linux_virtual_machine_scale_set.this.identity[0].principal_id
}
