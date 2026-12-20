variable "name" {
  description = "Name prefix used for all resources (e.g. \"myapp-prod\")."
  type        = string

  validation {
    condition     = length(var.name) > 0 && length(var.name) <= 32
    error_message = "The name must be between 1 and 32 characters."
  }
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC. Subnets are carved out of this block as /24s (or smaller for smaller VPC CIDRs)."
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "The vpc_cidr must be a valid IPv4 CIDR block."
  }
}

variable "az_count" {
  description = "Number of availability zones to spread subnets across. Defaults to 2 for multi-AZ high availability; must not exceed the AZs available in the chosen region."
  type        = number
  default     = 2

  validation {
    condition     = var.az_count >= 1 && var.az_count <= 6
    error_message = "The az_count must be between 1 and 6."
  }
}

variable "single_nat_gateway" {
  description = "If true, deploy a single NAT gateway (cost-optimized, single point of failure). If false, deploy one NAT gateway per AZ (high availability)."
  type        = bool
  default     = false
}

variable "enable_s3_gateway_endpoint" {
  description = "Deploy a free S3 gateway endpoint so private and database subnets reach S3 without crossing the public internet."
  type        = bool
  default     = true
}

variable "enable_ssm_endpoints" {
  description = "Deploy interface endpoints for SSM, SSM Messages, and EC2 Messages, enabling Session Manager access to instances without public IPs. Billed hourly per endpoint per AZ, so disabled by default."
  type        = bool
  default     = false
}

variable "web_ingress_cidrs" {
  description = "CIDR blocks allowed to reach the web tier security group on ports 80 and 443."
  type        = list(string)
  default     = ["0.0.0.0/0"]

  validation {
    condition = alltrue([
      for c in var.web_ingress_cidrs : can(cidrhost(c, 0))
    ])
    error_message = "Every entry in web_ingress_cidrs must be a valid IPv4 CIDR block."
  }
}

variable "app_port" {
  description = "Port the application tier listens on. The app tier security group allows this port from the web tier security group only."
  type        = number
  default     = 8080

  validation {
    condition     = var.app_port >= 1 && var.app_port <= 65535
    error_message = "The app_port must be between 1 and 65535."
  }
}

variable "db_port" {
  description = "Port the database tier listens on (e.g. 5432 for PostgreSQL, 3306 for MySQL). The database tier security group allows this port from the app tier security group only."
  type        = number
  default     = 5432

  validation {
    condition     = var.db_port >= 1 && var.db_port <= 65535
    error_message = "The db_port must be between 1 and 65535."
  }
}

variable "tags" {
  description = "Required tags. Must include Environment, Project, and Owner; the Region tag is applied automatically. Name tags are generated automatically. See docs/tagging-strategy.md."
  type        = map(string)
  default     = {}

  validation {
    condition = alltrue([
      for k in ["Environment", "Project", "Owner"] : contains(keys(var.tags), k)
    ])
    error_message = "tags must include the keys Environment, Project, and Owner (see docs/tagging-strategy.md)."
  }
}
