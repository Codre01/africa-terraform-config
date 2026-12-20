variable "name" {
  description = "Name of the flexible server. Lowercase letters, numbers, and hyphens (3-63 chars)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?$", var.name)) && length(var.name) >= 3 && length(var.name) <= 63
    error_message = "The name must be 3-63 characters of lowercase letters, numbers, and hyphens, starting and ending with a letter or number."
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

variable "engine" {
  description = "Database engine: postgres or mysql."
  type        = string
  default     = "postgres"

  validation {
    condition     = contains(["postgres", "mysql"], var.engine)
    error_message = "The engine must be postgres or mysql."
  }
}

variable "administrator_login" {
  description = "Administrator username."
  type        = string
  default     = "appadmin"
}

variable "administrator_password" {
  description = "Administrator password. Marked sensitive — supply it via a secret store or CI variable, never commit it."
  type        = string
  sensitive   = true
}

variable "sku_name" {
  description = "SKU name. When null, a burstable default is used per engine (postgres: B_Standard_B1ms, mysql: B_Standard_B1s)."
  type        = string
  default     = null
  nullable    = true
}

variable "storage_gb" {
  description = "Storage size in GB."
  type        = number
  default     = 32

  validation {
    condition     = var.storage_gb >= 20
    error_message = "The storage_gb must be at least 20."
  }
}

variable "engine_version" {
  description = "Engine version. When null, Azure uses its default version for the engine."
  type        = string
  default     = null
  nullable    = true
}

variable "backup_retention_days" {
  description = "Backup retention in days (1-35)."
  type        = number
  default     = 7

  validation {
    condition     = var.backup_retention_days >= 1 && var.backup_retention_days <= 35
    error_message = "The backup_retention_days must be between 1 and 35."
  }
}

variable "high_availability_mode" {
  description = "High availability mode: Disabled (default), SameZone, or ZoneRedundant. ZoneRedundant roughly doubles cost."
  type        = string
  default     = "Disabled"

  validation {
    condition     = contains(["Disabled", "SameZone", "ZoneRedundant"], var.high_availability_mode)
    error_message = "The high_availability_mode must be Disabled, SameZone, or ZoneRedundant."
  }
}

variable "delegated_subnet_id" {
  description = "ID of a subnet delegated to Microsoft.DBforPostgreSQL/flexibleServers or Microsoft.DBforMySQL/flexibleServers. When set (with private_dns_zone_id), the server is only reachable privately."
  type        = string
  default     = null
  nullable    = true
}

variable "private_dns_zone_id" {
  description = "ID of the private DNS zone for private access, e.g. the network module's privatelink.postgres.database.azure.com or privatelink.mysql.database.azure.com zone."
  type        = string
  default     = null
  nullable    = true
}

variable "public_network_access_enabled" {
  description = "Allow public network access when no delegated subnet is used. Firewall rules from allowed_cidrs still apply. Ignored when private access is configured."
  type        = bool
  default     = true
}

variable "allowed_cidrs" {
  description = "CIDR blocks or single IP addresses allowed through the firewall when public access is enabled. Empty by default, so no inbound is allowed."
  type        = list(string)
  default     = []

  validation {
    condition = alltrue([
      for c in var.allowed_cidrs : can(cidrhost(c, 0)) || can(regex("^[0-9]+\\.[0-9]+\\.[0-9]+\\.[0-9]+$", c))
    ])
    error_message = "Each entry must be a valid IPv4 CIDR block or a single IPv4 address."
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
