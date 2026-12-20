# Staging environment — production-like sizing, single NAT to control cost.
name               = "myapp-staging"
region             = "af-south-1"
az_count           = 2
single_nat_gateway = true

instance_type    = "t3.small"
min_size         = 2
desired_capacity = 2
max_size         = 4

db_instance_class      = "db.t3.small"
db_multi_az            = false
db_deletion_protection = false
db_skip_final_snapshot = true

enable_cloudtrail = false
enable_guardduty  = true

tags = {
  Environment = "staging"
  Project     = "myapp"
  Owner       = "platform-team"
}
