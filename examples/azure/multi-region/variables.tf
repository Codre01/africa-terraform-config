variable "name" {
  description = "Name prefix for both regional stacks."
  type        = string
  default     = "myapp-multiregion"
}

variable "primary_location" {
  description = "Primary Azure region. Defaults to South Africa North (Johannesburg), the Azure region nearest Nigeria."
  type        = string
  default     = "southafricanorth"
}

variable "failover_location" {
  description = "Failover Azure region. Defaults to West Europe (Amsterdam)."
  type        = string
  default     = "westeurope"
}

variable "admin_ssh_key" {
  description = "Public SSH key for the scale set admin user in both regions."
  type        = string
  sensitive   = true
}

variable "traffic_manager_relative_name" {
  description = "Globally unique DNS label for the Traffic Manager profile (becomes <label>.trafficmanager.net). When null, no Traffic Manager resources are created and both load balancer IPs are output instead."
  type        = string
  default     = null
  nullable    = true
}

variable "app_port" {
  description = "Application port; must match between both regional stacks."
  type        = number
  default     = 8080
}

variable "health_probe_path" {
  description = "HTTP path used by the load balancer probes and the Traffic Manager monitor."
  type        = string
  default     = "/health"
}

variable "vm_sku" {
  description = "VM size for both regional scale sets."
  type        = string
  default     = "Standard_B2s"
}

variable "tags" {
  description = "Required tags. Must include Environment, Project, and Owner; the Region tag is applied automatically per stack. See docs/tagging-strategy.md."
  type        = map(string)
  default     = {}

  validation {
    condition = alltrue([
      for k in ["Environment", "Project", "Owner"] : contains(keys(var.tags), k)
    ])
    error_message = "tags must include the keys Environment, Project, and Owner (see docs/tagging-strategy.md)."
  }
}
