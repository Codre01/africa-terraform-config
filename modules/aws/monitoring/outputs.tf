output "cloudtrail_arn" {
  description = "ARN of the CloudTrail trail, or null when enable_cloudtrail is false."
  value       = try(aws_cloudtrail.this[0].arn, null)
}

output "cloudtrail_bucket_name" {
  description = "Name of the S3 bucket holding CloudTrail logs."
  value       = try(aws_s3_bucket.cloudtrail[0].bucket, null)
}

output "cloudtrail_log_group_name" {
  description = "Name of the CloudWatch log group receiving CloudTrail events."
  value       = try(aws_cloudwatch_log_group.cloudtrail[0].name, null)
}

output "guardduty_detector_id" {
  description = "ID of the GuardDuty detector, or null when enable_guardduty is false."
  value       = try(aws_guardduty_detector.this[0].id, null)
}

output "alarm_topic_arn" {
  description = "ARN of the SNS topic that baseline alarms publish to. Subscribe additional endpoints (Lambda, SQS, chat webhooks) here."
  value       = aws_sns_topic.alarms.arn
}

output "dashboard_name" {
  description = "Name of the CloudWatch dashboard, or null when no resource identifiers were provided."
  value       = try(aws_cloudwatch_dashboard.this[0].dashboard_name, null)
}
