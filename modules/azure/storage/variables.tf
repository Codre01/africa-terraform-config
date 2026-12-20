variable "name" {
  description = "Storage account name. 3-24 characters of lowercase letters and numbers only, and globally unique across Azure."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.name))
    error_message = "Storage account names must be 3-24 characters of lowercase letters and numbers only."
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

variable "account_tier" {
  description = "Storage account tier."
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Standard", "Premium"], var.account_tier)
    error_message = "The account_tier must be Standard or Premium."
  }
}

variable "replication_type" {
  description = "Replication type: LRS (default), ZRS, GRS, RAGRS, GZRS, or RAGZRS. ZRS is recommended for production in regions with availability zones."
  type        = string
  default     = "LRS"

  validation {
    condition     = contains(["LRS", "ZRS", "GRS", "RAGRS", "GZRS", "RAGZRS"], var.replication_type)
    error_message = "The replication_type must be one of LRS, ZRS, GRS, RAGRS, GZRS, RAGZRS."
  }
}

variable "soft_delete_retention_days" {
  description = "Days to retain soft-deleted blobs and containers (1-365)."
  type        = number
  default     = 7

  validation {
    condition     = var.soft_delete_retention_days >= 1 && var.soft_delete_retention_days <= 365
    error_message = "The soft_delete_retention_days must be between 1 and 365."
  }
}

variable "enable_private_endpoint" {
  description = "Create a private endpoint for blob storage and disable public network access."
  type        = bool
  default     = false
}

variable "subnet_id" {
  description = "Subnet ID for the private endpoint. Required when enable_private_endpoint is true."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = !var.enable_private_endpoint || var.subnet_id != null
    error_message = "subnet_id is required when enable_private_endpoint is true."
  }
}

variable "private_dns_zone_id" {
  description = "ID of the privatelink.blob.core.windows.net private DNS zone (from the network module's private_dns_zone_ids output) to register the private endpoint in. Optional but recommended."
  type        = string
  default     = null
  nullable    = true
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
