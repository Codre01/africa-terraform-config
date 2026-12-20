# Staging environment — larger nodes, room to scale.
name               = "myapp-staging"
region             = "af-south-1"
az_count           = 2
single_nat_gateway = true

node_instance_types = ["t3.large"]
node_min_size       = 2
node_desired_size   = 3
node_max_size       = 6

tags = {
  Environment = "staging"
  Project     = "myapp"
  Owner       = "platform-team"
}
