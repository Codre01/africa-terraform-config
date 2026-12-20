output "bucket_name" {
  description = "Name of the S3 bucket (<name>-<account ID>)."
  value       = aws_s3_bucket.this.bucket
}

output "bucket_id" {
  description = "ID of the S3 bucket."
  value       = aws_s3_bucket.this.id
}

output "bucket_arn" {
  description = "ARN of the S3 bucket, for IAM policy statements."
  value       = aws_s3_bucket.this.arn
}

output "bucket_regional_domain_name" {
  description = "Regional domain name of the bucket, for application configuration."
  value       = aws_s3_bucket.this.bucket_regional_domain_name
}
