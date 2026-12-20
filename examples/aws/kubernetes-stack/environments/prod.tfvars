# Production environment — multi-AZ node group, per-AZ NAT gateways.
name               = "myapp-prod"
region             = "af-south-1"
az_count           = 3
single_nat_gateway = false

node_instance_types = ["m6i.large"]
node_min_size       = 3
node_desired_size   = 6
node_max_size       = 12

tags = {
  Environment = "prod"
  Project     = "myapp"
  Owner       = "platform-team"
}
