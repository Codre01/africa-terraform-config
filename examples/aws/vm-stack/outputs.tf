output "app_url" {
  description = "URL of the application load balancer."
  value       = "http://${module.compute.alb_dns_name}"
}

output "db_endpoint" {
  description = "RDS connection endpoint (address:port)."
  value       = module.database.endpoint
}

output "db_master_secret_arn" {
  description = "Secrets Manager ARN holding the RDS master credentials."
  value       = module.database.master_user_secret_arn
}

output "uploads_bucket_name" {
  description = "Name of the uploads S3 bucket."
  value       = module.storage.bucket_name
}

output "alarm_topic_arn" {
  description = "SNS topic ARN for alarm notifications."
  value       = module.monitoring.alarm_topic_arn
}

output "dashboard_name" {
  description = "CloudWatch dashboard name for this stack."
  value       = module.monitoring.dashboard_name
}
