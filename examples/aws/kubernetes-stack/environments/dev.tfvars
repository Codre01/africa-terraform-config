# Development environment — small node group, single NAT.
name               = "myapp-dev"
region             = "af-south-1"
az_count           = 2
single_nat_gateway = true

node_instance_types = ["t3.medium"]
node_min_size       = 1
node_desired_size   = 2
node_max_size       = 3

tags = {
  Environment = "dev"
  Project     = "myapp"
  Owner       = "platform-team"
}
