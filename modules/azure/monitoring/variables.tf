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

variable "retention_in_days" {
  description = "Log Analytics workspace data retention in days (30-730)."
  type        = number
  default     = 30

  validation {
    condition     = var.retention_in_days >= 30 && var.retention_in_days <= 730
    error_message = "The retention_in_days must be between 30 and 730."
  }
}

variable "enable_activity_log" {
  description = "Stream the subscription Activity Log into the Log Analytics workspace via a diagnostic setting."
  type        = bool
  default     = true
}

variable "activity_log_categories" {
  description = "Activity Log categories to stream."
  type        = list(string)
  default = [
    "Administrative",
    "Security",
    "ServiceHealth",
    "Alert",
    "Recommendation",
    "Policy",
    "Autoscale",
    "ResourceHealth",
  ]
}

variable "enable_defender" {
  description = "Enable Microsoft Defender for Cloud plans on the subscription."
  type        = bool
  default     = false
}

variable "defender_plans" {
  description = "Defender for Cloud plans to enable (resource types) when enable_defender is true."
  type        = list(string)
  default = [
    "VirtualMachines",
    "Storage",
    "KubernetesService",
    "KeyVaults",
  ]
}

variable "defender_tier" {
  description = "Pricing tier for Defender plans (e.g. Standard)."
  type        = string
  default     = "Standard"
}

variable "security_contact_email" {
  description = "Email for Microsoft Defender for Cloud security alert notifications. Null skips the contact."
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
