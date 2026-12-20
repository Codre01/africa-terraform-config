output "resource_group_name" {
  description = "Name of the resource group."
  value       = azurerm_resource_group.this.name
}

output "resource_group_id" {
  description = "ID of the resource group."
  value       = azurerm_resource_group.this.id
}

output "location" {
  description = "Azure region of the resources."
  value       = azurerm_resource_group.this.location
}

output "vnet_id" {
  description = "ID of the virtual network."
  value       = azurerm_virtual_network.this.id
}

output "vnet_name" {
  description = "Name of the virtual network."
  value       = azurerm_virtual_network.this.name
}

output "public_subnet_id" {
  description = "ID of the public subnet (load balancers, bastions)."
  value       = azurerm_subnet.public.id
}

output "private_subnet_id" {
  description = "ID of the private application subnet."
  value       = azurerm_subnet.private.id
}

output "database_subnet_id" {
  description = "ID of the isolated database subnet."
  value       = azurerm_subnet.database.id
}

output "web_nsg_id" {
  description = "ID of the web tier NSG."
  value       = azurerm_network_security_group.web.id
}

output "app_nsg_id" {
  description = "ID of the application tier NSG."
  value       = azurerm_network_security_group.app.id
}

output "database_nsg_id" {
  description = "ID of the database tier NSG."
  value       = azurerm_network_security_group.database.id
}

output "web_asg_id" {
  description = "ID of the web tier application security group. Attach web-facing NICs or scale sets to this ASG."
  value       = azurerm_application_security_group.web.id
}

output "app_asg_id" {
  description = "ID of the application tier application security group. Attach app NICs or scale sets to this ASG."
  value       = azurerm_application_security_group.app.id
}

output "database_asg_id" {
  description = "ID of the database tier application security group."
  value       = azurerm_application_security_group.database.id
}

output "nat_gateway_id" {
  description = "ID of the NAT gateway, or null when enable_nat_gateway is false."
  value       = var.enable_nat_gateway ? azurerm_nat_gateway.this[0].id : null
}

output "nat_public_ip_id" {
  description = "ID of the NAT gateway public IP, or null when enable_nat_gateway is false."
  value       = var.enable_nat_gateway ? azurerm_public_ip.nat[0].id : null
}

output "database_route_table_id" {
  description = "ID of the database subnet route table."
  value       = azurerm_route_table.database.id
}

output "private_dns_zone_ids" {
  description = "Map of private DNS zone name to zone ID."
  value       = { for name, zone in azurerm_private_dns_zone.this : name => zone.id }
}
