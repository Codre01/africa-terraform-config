# Production environment — multi-AZ everything, deletion protection, full auditing.
name               = "myapp-prod"
region             = "af-south-1"
az_count           = 3
single_nat_gateway = false

instance_type    = "t3.medium"
min_size         = 3
desired_capacity = 3
max_size         = 6

db_instance_class      = "db.t3.medium"
db_multi_az            = true
db_deletion_protection = true
db_skip_final_snapshot = false

enable_cloudtrail = true
enable_guardduty  = true

# Set via TF_VAR_alarm_notification_email or a gitignored secrets.tfvars.
alarm_notification_email = null

tags = {
  Environment = "prod"
  Project     = "myapp"
  Owner       = "platform-team"
}
