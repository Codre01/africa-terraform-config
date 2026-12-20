# Production environment — zonal scale set, zone-redundant database, Defender on.
name     = "myapp-prod"
location = "southafricanorth"

vm_sku         = "Standard_D2s_v5"
instance_count = 3
zones          = [1, 2, 3]

db_sku_name               = "GP_Standard_D2s_v3"
db_storage_gb             = 128
db_high_availability_mode = "ZoneRedundant"

# Subscription-level service: enable in ONE stack per subscription only.
enable_defender = true

# Set via TF_VAR_security_contact_email or a gitignored secrets file.
security_contact_email = null

tags = {
  Environment = "prod"
  Project     = "myapp"
  Owner       = "platform-team"
}
