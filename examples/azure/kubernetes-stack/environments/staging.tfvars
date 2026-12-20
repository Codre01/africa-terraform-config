# Staging environment — autoscaling enabled.
name     = "myapp-staging"
location = "southafricanorth"

node_vm_size = "Standard_B2ms"
node_count   = 2

enable_auto_scaling = true
node_min_count      = 2
node_max_count      = 4

tags = {
  Environment = "staging"
  Project     = "myapp"
  Owner       = "platform-team"
}
