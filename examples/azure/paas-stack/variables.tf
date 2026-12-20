variable "name" {
  description = "Name of the web app. Must be globally unique across Azure (it becomes <name>.azurewebsites.net). Lowercase letters, numbers, and hyphens."
  type        = string
  default     = "myapp-dev"

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?$", var.name)) && length(var.name) >= 2 && length(var.name) <= 60
    error_message = "The name must be 2-60 characters of lowercase letters, numbers, and hyphens, starting and ending with a letter or number."
  }
}

variable "location" {
  description = "Azure region. Defaults to South Africa North (Johannesburg), nearest to Nigeria."
  type        = string
  default     = "southafricanorth"
}

variable "sku_name" {
  description = "App Service plan SKU. Regional VNet integration requires Basic or higher."
  type        = string
  default     = "B1"
}

variable "linux_fx_version" {
  description = "Runtime stack, e.g. \"PYTHON|3.12\", \"NODE|20-lts\"."
  type        = string
  default     = "PYTHON|3.12"
}

variable "app_settings" {
  description = "Application settings for the web app. Sensitive values should come from a gitignored secrets file or Key Vault references."
  type        = map(string)
  default     = {}
}

variable "storage_account_name" {
  description = "Name of the storage account for app file uploads. 3-24 chars, lowercase letters and numbers only, globally unique across Azure."
  type        = string
  default     = "myappdevuploads"

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "storage_account_name must be 3-24 characters of lowercase letters and numbers only."
  }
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
