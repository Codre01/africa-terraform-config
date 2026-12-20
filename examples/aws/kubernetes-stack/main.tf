module "network" {
  source = "../../../modules/aws/network"

  name               = var.name
  az_count           = var.az_count
  single_nat_gateway = var.single_nat_gateway

  tags = var.tags
}

module "kubernetes" {
  source = "../../../modules/aws/kubernetes"

  name       = var.name
  subnet_ids = module.network.private_subnet_ids

  kubernetes_version  = var.kubernetes_version
  node_instance_types = var.node_instance_types
  node_min_size       = var.node_min_size
  node_desired_size   = var.node_desired_size
  node_max_size       = var.node_max_size

  tags = var.tags
}
