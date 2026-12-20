output "server_id" {
  description = "ID of the flexible server."
  value       = local.server_id
}

output "server_name" {
  description = "Name of the flexible server."
  value       = local.server_name
}

output "fqdn" {
  description = "Fully qualified domain name of the server, ready to hand to applications."
  value       = local.server_fqdn
}

output "engine" {
  description = "Database engine in use (postgres or mysql)."
  value       = var.engine
}

output "administrator_login" {
  description = "Administrator username. The password is the sensitive var.administrator_password input."
  value       = var.administrator_login
}

output "private_access" {
  description = "Whether the server is only reachable privately (delegated subnet configured)."
  value       = local.private_access
}
