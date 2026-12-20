variable "region" {
  description = "AWS region for the state bucket and lock table. Defaults to af-south-1 (Cape Town)."
  type        = string
  default     = "af-south-1"
}

variable "state_bucket_name" {
  description = "Exact name of the S3 bucket for Terraform state. Must be globally unique."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-.]{1,61}[a-z0-9]$", var.state_bucket_name))
    error_message = "state_bucket_name must be a valid S3 bucket name (3-63 chars, lowercase letters, numbers, hyphens, dots)."
  }
}

variable "lock_table_name" {
  description = "Name of the DynamoDB table for state locking."
  type        = string
  default     = "terraform-locks"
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
