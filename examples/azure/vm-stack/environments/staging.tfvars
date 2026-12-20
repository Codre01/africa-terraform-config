# Staging environment — production-like sizing.
name     = "myapp-staging"
location = "southafricanorth"

vm_sku         = "Standard_B2ms"
instance_count = 2
zones          = [1, 2]

db_sku_name               = "B_Standard_B2s"
db_storage_gb             = 64
db_high_availability_mode = "SameZone"

enable_defender = false

tags = {
  Environment = "staging"
  Project     = "myapp"
  Owner       = "platform-team"
}
