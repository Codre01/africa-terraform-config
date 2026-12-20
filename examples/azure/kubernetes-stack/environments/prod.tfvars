# Production environment — larger nodes, wide autoscaling range.
name     = "myapp-prod"
location = "southafricanorth"

node_vm_size = "Standard_D2s_v5"
node_count   = 3

enable_auto_scaling = true
node_min_count      = 3
node_max_count      = 10

tags = {
  Environment = "prod"
  Project     = "myapp"
  Owner       = "platform-team"
}
