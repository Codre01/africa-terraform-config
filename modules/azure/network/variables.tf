variable "name" {
  description = "Name prefix used for all resources (e.g. \"myapp-prod\")."
  type        = string

  validation {
    condition     = length(var.name) > 0 && length(var.name) <= 32
    error_message = "The name must be between 1 and 32 characters."
  }
}

variable "location" {
  description = "Azure region for all resources. Defaults to South Africa North (Johannesburg), the Azure region nearest Nigeria."
  type        = string
  default     = "southafricanorth"

  validation {
    condition     = length(var.location) > 0
    error_message = "The location must not be empty."
  }
}

variable "vnet_cidr" {
  description = "Address space for the virtual network. Subnets are carved out of this block."
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrhost(var.vnet_cidr, 0))
    error_message = "The vnet_cidr must be a valid IPv4 CIDR block."
  }
}

variable "web_ingress_cidrs" {
  description = "Sources allowed to reach the web tier on ports 80 and 443. Accepts CIDR blocks or Azure service tags (e.g. \"Internet\")."
  type        = list(string)
  default     = ["Internet"]

  validation {
    condition = alltrue([
      for c in var.web_ingress_cidrs : can(cidrhost(c, 0)) || can(regex("^[A-Za-z][A-Za-z0-9]*$", c))
    ])
    error_message = "Each entry must be a valid IPv4 CIDR block or an Azure service tag name (e.g. \"Internet\")."
  }
}

variable "app_port" {
  description = "Port the application tier listens on. The app tier NSG allows this port from the web tier ASG only."
  type        = number
  default     = 8080

  validation {
    condition     = var.app_port >= 1 && var.app_port <= 65535
    error_message = "The app_port must be between 1 and 65535."
  }
}

variable "db_port" {
  description = "Port the database tier listens on (e.g. 5432 for PostgreSQL, 3306 for MySQL). The database tier NSG allows this port from the app tier ASG only."
  type        = number
  default     = 5432

  validation {
    condition     = var.db_port >= 1 && var.db_port <= 65535
    error_message = "The db_port must be between 1 and 65535."
  }
}

variable "enable_nat_gateway" {
  description = "Deploy a Standard NAT gateway with a static public IP and associate it with the private subnet for outbound internet access."
  type        = bool
  default     = true
}

variable "private_dns_zones" {
  description = "Private DNS zones to create and link to the VNet, e.g. [\"privatelink.database.windows.net\", \"privatelink.blob.core.windows.net\"] for PaaS private endpoints."
  type        = list(string)
  default     = []

  validation {
    condition = alltrue([
      for z in var.private_dns_zones : can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)+$", z))
    ])
    error_message = "Each zone must be a valid lowercase DNS name (e.g. \"privatelink.blob.core.windows.net\")."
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
