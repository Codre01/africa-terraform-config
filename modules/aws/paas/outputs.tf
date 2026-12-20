output "application_name" {
  description = "Name of the Elastic Beanstalk application."
  value       = aws_elastic_beanstalk_application.this.name
}

output "environment_name" {
  description = "Name of the Elastic Beanstalk environment."
  value       = aws_elastic_beanstalk_environment.this.name
}

output "environment_id" {
  description = "ID of the Elastic Beanstalk environment."
  value       = aws_elastic_beanstalk_environment.this.id
}

output "endpoint_url" {
  description = "URL of the environment's load balancer (LoadBalanced environments)."
  value       = aws_elastic_beanstalk_environment.this.endpoint_url
}

output "cname" {
  description = "CNAME of the environment, e.g. for Route 53 alias records."
  value       = aws_elastic_beanstalk_environment.this.cname
}

output "service_role_name" {
  description = "Name of the IAM service role used by Elastic Beanstalk."
  value       = aws_iam_role.service.name
}

output "instance_role_name" {
  description = "Name of the IAM role used by the environment instances."
  value       = aws_iam_role.ec2.name
}
