variable "name" {
  description = "Identifier for the DB instance and subnet group. Lowercase letters, numbers, and hyphens (e.g. \"myapp-prod-db\")."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?$", var.name)) && length(var.name) <= 63
    error_message = "The name must be 1-63 characters of lowercase letters, numbers, and hyphens, starting and ending with a letter or number."
  }
}

variable "database_subnet_ids" {
  description = "Subnet IDs for the DB subnet group. Use the network module's database_subnet_ids output. Multi-AZ requires subnets in at least two AZs."
  type        = list(string)

  validation {
    condition     = length(var.database_subnet_ids) >= 2
    error_message = "At least two database subnets (in different AZs) are required."
  }
}

variable "security_group_id" {
  description = "Security group ID for the DB instance. Use the network module's database_security_group_id output."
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

variable "engine_version" {
  description = "Engine version. When null, AWS uses its default version for the engine."
  type        = string
  default     = null
  nullable    = true
}

variable "instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t3.micro"
}

variable "allocated_storage" {
  description = "Allocated storage in GiB."
  type        = number
  default     = 20

  validation {
    condition     = var.allocated_storage >= 20
    error_message = "The allocated_storage must be at least 20 GiB."
  }
}

variable "max_allocated_storage" {
  description = "Upper bound in GiB for storage autoscaling. Set to 0 to disable autoscaling."
  type        = number
  default     = 100

  validation {
    condition     = var.max_allocated_storage >= 0
    error_message = "The max_allocated_storage must be 0 or greater."
  }
}

variable "db_name" {
  description = "Name of the initial database to create."
  type        = string
  default     = "app"
}

variable "username" {
  description = "Master username. The master password is generated and stored in Secrets Manager by RDS itself (manage_master_user_password), so no password ever passes through Terraform state."
  type        = string
  default     = "appadmin"
}

variable "multi_az" {
  description = "Enable multi-AZ deployment for high availability."
  type        = bool
  default     = true
}

variable "backup_retention_period" {
  description = "Automated backup retention in days (0-35)."
  type        = number
  default     = 7

  validation {
    condition     = var.backup_retention_period >= 0 && var.backup_retention_period <= 35
    error_message = "The backup_retention_period must be between 0 and 35 days."
  }
}

variable "deletion_protection" {
  description = "Prevent accidental deletion of the DB instance."
  type        = bool
  default     = true
}

variable "skip_final_snapshot" {
  description = "Skip the final snapshot when destroying the instance. Keep false for production data."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Required tags. Must include Environment, Project, and Owner; the Region tag is applied automatically. See docs/tagging-strategy.md."
  type        = map(string)
  default     = {}

  validation {
    condition = alltrue([
      for k in ["Environment", "Project", "Owner"] : contains(keys(var.tags), k)
    ])
    error_message = "tags must include the keys Environment, Project, and Owner (see docs/tagging-strategy.md)."
  }
}
