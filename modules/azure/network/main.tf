locals {
  # Carve subnets out of the VNet CIDR with newbits = 8 (a /16 VNet yields
  # /24 subnets): public uses host number 0, private 10, database 20.
  public_subnet_cidr   = cidrsubnet(var.vnet_cidr, 8, 0)
  private_subnet_cidr  = cidrsubnet(var.vnet_cidr, 8, 10)
  database_subnet_cidr = cidrsubnet(var.vnet_cidr, 8, 20)

  tags = merge(var.tags, { Region = var.location })
}

resource "azurerm_resource_group" "this" {
  name     = "${var.name}-rg"
  location = var.location

  tags = local.tags
}

resource "azurerm_virtual_network" "this" {
  name                = "${var.name}-vnet"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  address_space       = [var.vnet_cidr]

  tags = local.tags
}

# Azure VNets are regional: every subnet automatically spans all availability
# zones in the region, unlike AWS where each subnet lives in a single AZ.
# Zonal placement of VMs is handled by the compute modules.
resource "azurerm_subnet" "public" {
  name                 = "${var.name}-public"
  resource_group_name  = azurerm_resource_group.this.name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = [local.public_subnet_cidr]
}

resource "azurerm_subnet" "private" {
  name                 = "${var.name}-private"
  resource_group_name  = azurerm_resource_group.this.name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = [local.private_subnet_cidr]
}

resource "azurerm_subnet" "database" {
  name                 = "${var.name}-database"
  resource_group_name  = azurerm_resource_group.this.name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = [local.database_subnet_cidr]
}

# Application security groups let NSG rules reference tiers logically — the
# Azure equivalent of AWS security group chaining. Compute modules attach
# NICs or VM scale sets to these ASGs.
resource "azurerm_application_security_group" "web" {
  name                = "${var.name}-asg-web"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name

  tags = local.tags
}

resource "azurerm_application_security_group" "app" {
  name                = "${var.name}-asg-app"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name

  tags = local.tags
}

resource "azurerm_application_security_group" "database" {
  name                = "${var.name}-asg-database"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name

  tags = local.tags
}
