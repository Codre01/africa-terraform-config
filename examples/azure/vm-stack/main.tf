module "network" {
  source = "../../../modules/azure/network"

  name     = var.name
  location = var.location

  # Private DNS zone for the PostgreSQL flexible server's private access.
  private_dns_zones = ["privatelink.postgres.database.azure.com"]

  tags = var.tags
}

# Subnet delegated to the PostgreSQL flexible server. Created here (not in the
# network module) because delegation is specific to this stack's database
# engine. No NSG or route table is associated: delegated subnets for flexible
# servers manage their own network policy.
resource "azurerm_subnet" "db_delegated" {
  name                 = "${var.name}-db-delegated"
  resource_group_name  = module.network.resource_group_name
  virtual_network_name = module.network.vnet_name
  address_prefixes     = [var.db_delegated_subnet_prefix]

  delegation {
    name = "db-delegation"

    service_delegation {
      name = "Microsoft.DBforPostgreSQL/flexibleServers"
    }
  }
}

module "database" {
  source = "../../../modules/azure/database"

  name                = "${var.name}-db"
  resource_group_name = module.network.resource_group_name
  location            = module.network.location

  engine                 = "postgres"
  administrator_login    = var.db_administrator_login
  administrator_password = var.db_administrator_password

  sku_name               = var.db_sku_name
  storage_gb             = var.db_storage_gb
  high_availability_mode = var.db_high_availability_mode

  # Private access only: the server is reachable solely from the VNet.
  delegated_subnet_id = azurerm_subnet.db_delegated.id
  private_dns_zone_id = module.network.private_dns_zone_ids["privatelink.postgres.database.azure.com"]

  tags = var.tags
}

module "compute" {
  source = "../../../modules/azure/compute-vm"

  name                = var.name
  resource_group_name = module.network.resource_group_name
  location            = module.network.location

  subnet_id  = module.network.private_subnet_id
  app_nsg_id = module.network.app_nsg_id
  app_asg_id = module.network.app_asg_id

  vm_sku         = var.vm_sku
  instance_count = var.instance_count
  zones          = var.zones

  admin_username = var.admin_username
  admin_ssh_key  = var.admin_ssh_key
  app_port       = var.app_port

  tags = var.tags
}

module "monitoring" {
  source = "../../../modules/azure/monitoring"

  name                = var.name
  resource_group_name = module.network.resource_group_name
  location            = module.network.location

  enable_defender        = var.enable_defender
  security_contact_email = var.security_contact_email

  tags = var.tags
}
