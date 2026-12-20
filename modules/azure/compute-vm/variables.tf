variable "name" {
  description = "Name prefix used for all resources (e.g. \"myapp-prod\")."
  type        = string

  validation {
    condition     = length(var.name) > 0 && length(var.name) <= 32
    error_message = "The name must be between 1 and 32 characters."
  }
}

variable "resource_group_name" {
  description = "Name of the resource group. Use the network module's resource_group_name output."
  type        = string
}

variable "location" {
  description = "Azure region for all resources. Use the network module's location output."
  type        = string
}

variable "subnet_id" {
  description = "ID of the subnet for the scale set instances. Use the network module's private_subnet_id output."
  type        = string
}

variable "app_nsg_id" {
  description = "ID of the app tier NSG from the network module (app_nsg_id output). This module appends two rules to it: one allowing load balancer health probes from the AzureLoadBalancer service tag, and one allowing app_port from var.client_source_prefixes — a Standard public load balancer preserves client source IPs, so the baseline ASG-only rule is not sufficient."
  type        = string
}

variable "app_asg_id" {
  description = "ID of the app tier application security group. Use the network module's app_asg_id output; scale set NICs are attached to it."
  type        = string
}

variable "vm_sku" {
  description = "VM size for scale set instances."
  type        = string
  default     = "Standard_B2s"
}

variable "instance_count" {
  description = "Number of instances in the scale set."
  type        = number
  default     = 2

  validation {
    condition     = var.instance_count >= 1
    error_message = "The instance_count must be at least 1."
  }
}

variable "zones" {
  description = "Availability zones to spread instances across, e.g. [1, 2, 3] in southafricanorth. Null deploys a regional scale set."
  type        = list(number)
  default     = null
  nullable    = true
}

variable "admin_username" {
  description = "Admin username for the instances."
  type        = string
  default     = "azureuser"
}

variable "admin_ssh_key" {
  description = "Public SSH key for the admin user. Password authentication is disabled."
  type        = string
  sensitive   = true
}

variable "app_port" {
  description = "Port the application listens on. Must match the app_port given to the network module."
  type        = number
  default     = 8080

  validation {
    condition     = var.app_port >= 1 && var.app_port <= 65535
    error_message = "The app_port must be between 1 and 65535."
  }
}

variable "health_probe_path" {
  description = "HTTP path the load balancer probe uses to check instance health."
  type        = string
  default     = "/health"
}

variable "client_source_prefixes" {
  description = "Source CIDRs or service tags allowed to reach app_port through the load balancer. Standard load balancers preserve client source IPs, so this typically includes \"Internet\"."
  type        = list(string)
  default     = ["Internet"]

  validation {
    condition = alltrue([
      for c in var.client_source_prefixes : can(cidrhost(c, 0)) || can(regex("^[A-Za-z][A-Za-z0-9]*$", c))
    ])
    error_message = "Each entry must be a valid IPv4 CIDR block or an Azure service tag name (e.g. \"Internet\")."
  }
}

variable "source_image_reference" {
  description = "VM marketplace image. Defaults to Ubuntu 24.04 LTS (Canonical:ubuntu-24_04-lts:server:latest)."
  type = object({
    publisher = string
    offer     = string
    sku       = string
    version   = string
  })
  default = {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
}

variable "custom_data_template_file" {
  description = "Path to a custom cloud-init template file, rendered with templatefile() and base64-encoded into custom_data. Available variables: name, app_port, health_probe_path, plus anything in custom_data_vars. When null, a default template that starts a minimal HTTP server is used."
  type        = string
  default     = null
  nullable    = true
}

variable "custom_data_vars" {
  description = "Extra variables passed to the custom data template."
  type        = map(string)
  default     = {}
}

variable "upgrade_mode" {
  description = "Upgrade mode for the scale set: Manual (default) applies configuration changes only when you trigger an upgrade; Automatic rolls instances automatically."
  type        = string
  default     = "Manual"

  validation {
    condition     = contains(["Manual", "Automatic", "Rolling"], var.upgrade_mode)
    error_message = "The upgrade_mode must be Manual, Automatic, or Rolling."
  }
}

variable "tags" {
  description = "Required tags. Must include Environment, Project, and Owner; the Region tag is applied automatically from location. See docs/tagging-strategy.md."
  type        = map(string)
  default     = {}

  validation {
    condition = alltrue([
      for k in ["Environment", "Project", "Owner"] : contains(keys(var.tags), k)
    ])
    error_message = "tags must include the keys Environment, Project, and Owner (see docs/tagging-strategy.md)."
  }
}
