output "db_instance_id" {
  description = "ID of the RDS instance."
  value       = aws_db_instance.this.id
}

output "identifier" {
  description = "Identifier of the RDS instance."
  value       = aws_db_instance.this.identifier
}

output "endpoint" {
  description = "Connection endpoint in address:port form, ready to hand to applications."
  value       = aws_db_instance.this.endpoint
}

output "address" {
  description = "Hostname of the RDS instance."
  value       = aws_db_instance.this.address
}

output "port" {
  description = "Port of the RDS instance."
  value       = aws_db_instance.this.port
}

output "db_name" {
  description = "Name of the initial database."
  value       = aws_db_instance.this.db_name
}

output "engine" {
  description = "Database engine in use."
  value       = aws_db_instance.this.engine
}

output "master_user_secret_arn" {
  description = "ARN of the Secrets Manager secret holding the master credentials (generated and rotated by RDS). Grant secretsmanager:GetSecretValue on this ARN to compute workloads that need database access."
  value       = try(aws_db_instance.this.master_user_secret[0].secret_arn, null)
}

output "db_subnet_group_name" {
  description = "Name of the DB subnet group."
  value       = aws_db_subnet_group.this.name
}
