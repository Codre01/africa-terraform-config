output "primary_alb_dns_name" {
  description = "DNS name of the primary region's load balancer."
  value       = module.compute_primary.alb_dns_name
}

output "failover_alb_dns_name" {
  description = "DNS name of the failover region's load balancer."
  value       = module.compute_failover.alb_dns_name
}

output "app_url" {
  description = "Failover URL (http://app.<domain_name>), or null when domain_name is not set."
  value       = var.domain_name == null ? null : "http://app.${var.domain_name}"
}

output "name_servers" {
  description = "Route 53 name servers for the created zone — delegate your domain to these. Null when domain_name is not set."
  value       = try(aws_route53_zone.this[0].name_servers, null)
}
