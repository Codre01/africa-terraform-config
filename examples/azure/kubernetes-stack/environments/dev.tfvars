# Development environment — small node pool, no autoscaler.
name     = "myapp-dev"
location = "southafricanorth"

node_vm_size = "Standard_B2s"
node_count   = 1

enable_auto_scaling = false

tags = {
  Environment = "dev"
  Project     = "myapp"
  Owner       = "platform-team"
}
