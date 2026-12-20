# Route table for the database subnet. The single route drops all
# internet-bound traffic (next hop "None"), giving defense in depth on top of
# the NSG deny rule: even if an NSG rule is misconfigured, packets leave the
# subnet nowhere.
resource "azurerm_route_table" "database" {
  name                = "${var.name}-rt-database"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name

  tags = local.tags
}

resource "azurerm_route" "database_drop_internet" {
  name                = "drop-internet"
  resource_group_name = azurerm_resource_group.this.name
  route_table_name    = azurerm_route_table.database.name
  address_prefix      = "0.0.0.0/0"
  next_hop_type       = "None"
}

resource "azurerm_subnet_route_table_association" "database" {
  subnet_id      = azurerm_subnet.database.id
  route_table_id = azurerm_route_table.database.id
}
