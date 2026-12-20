module "network" {
  source = "../../../modules/azure/network"

  name     = var.name
  location = var.location

  tags = var.tags
}

module "monitoring" {
  source = "../../../modules/azure/monitoring"

  name                = var.name
  resource_group_name = module.network.resource_group_name
  location            = module.network.location

  tags = var.tags
}

module "kubernetes" {
  source = "../../../modules/azure/kubernetes"

  name                = var.name
  resource_group_name = module.network.resource_group_name
  location            = module.network.location

  # Nodes run in the private subnet; the cluster identity and kubelet
  # outbound traffic use the network module's NAT gateway.
  subnet_id = module.network.private_subnet_id

  kubernetes_version = var.kubernetes_version
  node_vm_size       = var.node_vm_size
  node_count         = var.node_count

  enable_auto_scaling = var.enable_auto_scaling
  node_min_count      = var.node_min_count
  node_max_count      = var.node_max_count

  # Ship cluster logs and metrics to this stack's Log Analytics workspace.
  log_analytics_workspace_id = module.monitoring.workspace_resource_id

  tags = var.tags
}
