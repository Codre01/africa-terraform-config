output "state_bucket_name" {
  description = "Name of the state bucket — use as `bucket` in backend.hcl."
  value       = aws_s3_bucket.state.bucket
}

output "lock_table_name" {
  description = "Name of the lock table — use as `dynamodb_table` in backend.hcl."
  value       = aws_dynamodb_table.locks.name
}

output "backend_hcl_example" {
  description = "Copy-paste backend configuration for a stack."
  value       = <<-EOT
    bucket         = "${aws_s3_bucket.state.bucket}"
    key            = "<stack>/<env>/terraform.tfstate"
    region         = "${var.region}"
    dynamodb_table = "${aws_dynamodb_table.locks.name}"
    encrypt        = true
  EOT
}
