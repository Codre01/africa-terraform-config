output "primary_lb_ip" {
  description = "Public IP of the primary region's load balancer."
  value       = module.compute_primary.lb_public_ip_address
}

output "failover_lb_ip" {
  description = "Public IP of the failover region's load balancer."
  value       = module.compute_failover.lb_public_ip_address
}

output "traffic_manager_fqdn" {
  description = "FQDN of the Traffic Manager profile (<label>.trafficmanager.net), or null when traffic_manager_relative_name is not set. Point your custom domain's CNAME here."
  value       = try(azurerm_traffic_manager_profile.this[0].fqdn, null)
}
