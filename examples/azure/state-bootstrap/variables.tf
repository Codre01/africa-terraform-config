variable "location" {
  description = "Azure region for the state resources. Defaults to South Africa North (Johannesburg)."
  type        = string
  default     = "southafricanorth"
}

variable "resource_group_name" {
  description = "Name of the resource group for the state storage account."
  type        = string
  default     = "terraform-state-rg"
}

variable "storage_account_name" {
  description = "Name of the storage account for Terraform state. 3-24 chars, lowercase letters and numbers only, globally unique across Azure."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "storage_account_name must be 3-24 characters of lowercase letters and numbers only."
  }
}

variable "container_name" {
  description = "Name of the blob container holding state files."
  type        = string
  default     = "tfstate"
}

variable "tags" {
  description = "Required tags. Must include Environment, Project, and Owner; Region is auto-applied."
  type        = map(string)
  default = {
    Environment = "shared"
    Project     = "terraform-state"
    Owner       = "platform-team"
  }

  validation {
    condition = alltrue([
      for k in ["Environment", "Project", "Owner"] : contains(keys(var.tags), k)
    ])
    error_message = "tags must include the keys Environment, Project, and Owner (see docs/tagging-strategy.md)."
  }
}
