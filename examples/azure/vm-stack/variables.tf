variable "name" {
  description = "Name prefix for the stack (e.g. \"myapp-dev\"). Lowercase letters, numbers, and hyphens — it feeds resource names with strict casing rules."
  type        = string
  default     = "myapp-dev"

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?$", var.name)) && length(var.name) <= 24
    error_message = "The name must be lowercase letters, numbers, and hyphens, at most 24 characters (it is embedded in database and storage names)."
  }
}

variable "location" {
  description = "Azure region. Defaults to South Africa North (Johannesburg), nearest to Nigeria."
  type        = string
  default     = "southafricanorth"
}

variable "vm_sku" {
  description = "VM size for the scale set."
  type        = string
  default     = "Standard_B2s"
}

variable "instance_count" {
  description = "Number of VM scale set instances."
  type        = number
  default     = 2
}

variable "zones" {
  description = "Availability zones for the scale set, e.g. [1, 2, 3]. Null deploys a regional scale set."
  type        = list(number)
  default     = null
  nullable    = true
}

variable "admin_username" {
  description = "Admin username for the VMs."
  type        = string
  default     = "azureuser"
}

variable "admin_ssh_key" {
  description = "Public SSH key for the admin user. Sensitive: supply via TF_VAR_admin_ssh_key or a gitignored secrets file, never commit it."
  type        = string
  sensitive   = true
}

variable "app_port" {
  description = "Port the application listens on."
  type        = number
  default     = 8080
}

variable "db_administrator_login" {
  description = "Database administrator username."
  type        = string
  default     = "appadmin"
}

variable "db_administrator_password" {
  description = "Database administrator password. Sensitive: supply via TF_VAR_db_administrator_password, never commit it."
  type        = string
  sensitive   = true
}

variable "db_sku_name" {
  description = "Database SKU. Null uses the module's burstable default (B_Standard_B1ms for postgres)."
  type        = string
  default     = null
  nullable    = true
}

variable "db_storage_gb" {
  description = "Database storage in GB."
  type        = number
  default     = 32
}

variable "db_high_availability_mode" {
  description = "Database HA mode: Disabled, SameZone, or ZoneRedundant."
  type        = string
  default     = "Disabled"
}

variable "db_delegated_subnet_prefix" {
  description = "CIDR for the subnet delegated to the flexible server. Must not overlap the module subnets (10.0.0.0/24, 10.0.10.0/24, 10.0.20.0/24)."
  type        = string
  default     = "10.0.40.0/24"

  validation {
    condition     = can(cidrhost(var.db_delegated_subnet_prefix, 0))
    error_message = "db_delegated_subnet_prefix must be a valid IPv4 CIDR block."
  }
}

variable "enable_defender" {
  description = "Enable Microsoft Defender for Cloud plans on the subscription. Subscription-level: enable in ONE stack only."
  type        = bool
  default     = false
}

variable "security_contact_email" {
  description = "Email for Defender security alert notifications. Null skips the contact."
  type        = string
  default     = null
  nullable    = true
}

variable "tags" {
  description = "Required tags. Must include Environment, Project, and Owner; Region is auto-applied."
  type        = map(string)
  default     = {}

  validation {
    condition = alltrue([
      for k in ["Environment", "Project", "Owner"] : contains(keys(var.tags), k)
    ])
    error_message = "tags must include the keys Environment, Project, and Owner (see docs/tagging-strategy.md)."
  }
}
