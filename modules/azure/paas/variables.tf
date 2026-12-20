variable "name" {
  description = "Name of the web app (also prefixes the plan and integration subnet). The web app name must be globally unique across Azure — it becomes <name>.azurewebsites.net."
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

variable "virtual_network_name" {
  description = "Name of the VNet to integrate with. Use the network module's vnet_name output. The module creates a dedicated delegated subnet in this VNet for regional VNet integration."
  type        = string
}

variable "integration_subnet_prefix" {
  description = "CIDR for the App Service integration subnet created in the VNet. Must not overlap existing subnets — with the network module's default layout, 10.0.30.0/24 is free (public=0, private=10, database=20). Requires at least a /26."
  type        = string
  default     = "10.0.30.0/24"

  validation {
    condition     = can(cidrhost(var.integration_subnet_prefix, 0))
    error_message = "The integration_subnet_prefix must be a valid IPv4 CIDR block."
  }
}

variable "sku_name" {
  description = "App Service plan SKU. Regional VNet integration requires Basic or higher, so the default is B1. Free (F1) and Shared (D1) tiers are not supported by this module."
  type        = string
  default     = "B1"
}

variable "linux_fx_version" {
  description = "Runtime stack for the Linux web app, e.g. \"PYTHON|3.12\", \"NODE|20-lts\", \"DOTNETCORE|8.0\", \"JAVA|17-java17\"."
  type        = string
  default     = "PYTHON|3.12"
}

variable "app_settings" {
  description = "Application settings (environment variables) for the web app."
  type        = map(string)
  default     = {}
}

variable "always_on" {
  description = "Keep the app loaded to avoid cold starts. Requires a Basic tier or higher."
  type        = bool
  default     = true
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
