module "network" {
  source = "../../../modules/azure/network"

  name     = var.name
  location = var.location

  # Private DNS zone for the storage account's blob private endpoint.
  private_dns_zones = ["privatelink.blob.core.windows.net"]

  tags = var.tags
}

module "paas" {
  source = "../../../modules/azure/paas"

  name                = var.name
  resource_group_name = module.network.resource_group_name
  location            = module.network.location

  # Regional VNet integration: the app's outbound traffic routes into the
  # VNet, so it can reach the storage private endpoint privately.
  # The module creates the delegated integration subnet itself
  # (default 10.0.30.0/24, clear of the network module's subnets).
  virtual_network_name = module.network.vnet_name

  sku_name         = var.sku_name
  linux_fx_version = var.linux_fx_version
  app_settings     = var.app_settings

  tags = var.tags
}

module "storage" {
  source = "../../../modules/azure/storage"

  name                = var.storage_account_name
  resource_group_name = module.network.resource_group_name
  location            = module.network.location

  # Private endpoint in the private subnet: the account has no public
  # endpoint and is reachable only from the VNet (including the app via
  # VNet integration).
  enable_private_endpoint = true
  subnet_id               = module.network.private_subnet_id
  private_dns_zone_id     = module.network.private_dns_zone_ids["privatelink.blob.core.windows.net"]

  tags = var.tags
}
