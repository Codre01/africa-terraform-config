# Development environment — minimal, cost-optimized.
name               = "myapp-dev"
region             = "af-south-1"
az_count           = 2
single_nat_gateway = true

instance_type    = "t3.micro"
min_size         = 1
desired_capacity = 1
max_size         = 2

db_instance_class      = "db.t3.micro"
db_multi_az            = false
db_deletion_protection = false
db_skip_final_snapshot = true

enable_cloudtrail = false
enable_guardduty  = false

tags = {
  Environment = "dev"
  Project     = "myapp"
  Owner       = "platform-team"
}
