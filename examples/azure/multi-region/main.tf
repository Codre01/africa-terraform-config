# Two complete regional stacks in one subscription, distinguished by name
# prefix and location.
module "network_primary" {
  source = "../../../modules/azure/network"

  name     = "${var.name}-primary"
  location = var.primary_location
  tags     = var.tags
}

module "compute_primary" {
  source = "../../../modules/azure/compute-vm"

  name                = "${var.name}-primary"
  resource_group_name = module.network_primary.resource_group_name
  location            = module.network_primary.location
  subnet_id           = module.network_primary.private_subnet_id
  app_nsg_id          = module.network_primary.app_nsg_id
  app_asg_id          = module.network_primary.app_asg_id

  admin_ssh_key     = var.admin_ssh_key
  app_port          = var.app_port
  health_probe_path = var.health_probe_path
  vm_sku            = var.vm_sku

  # Traffic Manager probes arrive from Azure infrastructure addresses, which
  # the Internet service tag does not cover — allow the dedicated tag too.
  client_source_prefixes = ["Internet", "AzureTrafficManager"]

  tags = var.tags
}

module "network_failover" {
  source = "../../../modules/azure/network"

  name     = "${var.name}-failover"
  location = var.failover_location
  tags     = var.tags
}

module "compute_failover" {
  source = "../../../modules/azure/compute-vm"

  name                = "${var.name}-failover"
  resource_group_name = module.network_failover.resource_group_name
  location            = module.network_failover.location
  subnet_id           = module.network_failover.private_subnet_id
  app_nsg_id          = module.network_failover.app_nsg_id
  app_asg_id          = module.network_failover.app_asg_id

  admin_ssh_key     = var.admin_ssh_key
  app_port          = var.app_port
  health_probe_path = var.health_probe_path
  vm_sku            = var.vm_sku

  client_source_prefixes = ["Internet", "AzureTrafficManager"]

  tags = var.tags
}

# --- DNS failover (optional, enabled when traffic_manager_relative_name is set) ---
resource "azurerm_traffic_manager_profile" "this" {
  count = var.traffic_manager_relative_name == null ? 0 : 1

  name                   = "${var.name}-tm"
  resource_group_name    = module.network_primary.resource_group_name
  traffic_routing_method = "Priority"

  dns_config {
    relative_name = var.traffic_manager_relative_name
    ttl           = 60
  }

  monitor_config {
    protocol                     = "HTTP"
    port                         = 80 # the load balancer frontend port
    path                         = var.health_probe_path
    interval_in_seconds          = 30
    timeout_in_seconds           = 10
    tolerated_number_of_failures = 3
  }

  tags = var.tags
}

resource "azurerm_traffic_manager_azure_endpoint" "primary" {
  count = var.traffic_manager_relative_name == null ? 0 : 1

  name               = "primary"
  profile_id         = azurerm_traffic_manager_profile.this[0].id
  target_resource_id = module.compute_primary.public_ip_id
  priority           = 1
  enabled            = true
}

resource "azurerm_traffic_manager_azure_endpoint" "failover" {
  count = var.traffic_manager_relative_name == null ? 0 : 1

  name               = "failover"
  profile_id         = azurerm_traffic_manager_profile.this[0].id
  target_resource_id = module.compute_failover.public_ip_id
  priority           = 2
  enabled            = true
}
