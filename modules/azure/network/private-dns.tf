# Private DNS zones for PaaS and private endpoints (e.g. Azure Database,
# Storage, App Service), each linked to the VNet so resources inside resolve
# private endpoint IPs. Disabled by default; pass zone names via
# var.private_dns_zones.
resource "azurerm_private_dns_zone" "this" {
  for_each = toset(var.private_dns_zones)

  name                = each.value
  resource_group_name = azurerm_resource_group.this.name

  tags = local.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "this" {
  for_each = toset(var.private_dns_zones)

  # Link names are limited to 80 characters; zone names can be long.
  name                = substr("${var.name}-dns-link-${replace(each.value, ".", "-")}", 0, 80)
  private_dns_zone_id = azurerm_private_dns_zone.this[each.value].id
  virtual_network_id  = azurerm_virtual_network.this.id

  tags = local.tags
}
