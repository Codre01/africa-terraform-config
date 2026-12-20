output "alb_dns_name" {
  description = "DNS name of the application load balancer. Point your users (or Route 53 alias) here."
  value       = aws_lb.this.dns_name
}

output "alb_arn" {
  description = "ARN of the application load balancer."
  value       = aws_lb.this.arn
}

output "alb_zone_id" {
  description = "Route 53 zone ID of the load balancer, for alias records."
  value       = aws_lb.this.zone_id
}

output "alb_arn_suffix" {
  description = "ARN suffix of the load balancer (e.g. app/myapp-alb/1234...), used as the LoadBalancer dimension in CloudWatch alarms — pass to the monitoring module."
  value       = aws_lb.this.arn_suffix
}

output "target_group_arn" {
  description = "ARN of the target group instances register into."
  value       = aws_lb_target_group.this.arn
}

output "asg_name" {
  description = "Name of the Auto Scaling Group."
  value       = aws_autoscaling_group.this.name
}

output "launch_template_id" {
  description = "ID of the launch template."
  value       = aws_launch_template.this.id
}

output "ami_id" {
  description = "AMI ID actually used for the instances."
  value       = local.ami_id
}

output "instance_role_name" {
  description = "Name of the IAM role attached to instances."
  value       = aws_iam_role.instance.name
}

output "instance_role_arn" {
  description = "ARN of the IAM role attached to instances."
  value       = aws_iam_role.instance.arn
}
