# Development environment — minimal, cost-optimized.
name     = "myapp-dev"
location = "southafricanorth"

vm_sku         = "Standard_B2s"
instance_count = 1
zones          = null

db_sku_name               = null # burstable default
db_storage_gb             = 32
db_high_availability_mode = "Disabled"

enable_defender = false

tags = {
  Environment = "dev"
  Project     = "myapp"
  Owner       = "platform-team"
}

# Sensitive values are NOT in this file. Supply them via environment:
#   export TF_VAR_admin_ssh_key="ssh-ed25519 AAAA..."
#   export TF_VAR_db_administrator_password="..."
