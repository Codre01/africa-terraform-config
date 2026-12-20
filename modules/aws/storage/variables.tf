variable "name" {
  description = "Prefix for the bucket name. The full bucket name is <name>-<AWS account ID>, which keeps it unique within the account. Lowercase letters, numbers, and hyphens."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?$", var.name)) && length(var.name) >= 3 && length(var.name) <= 50
    error_message = "The name must be 3-50 characters of lowercase letters, numbers, and hyphens, starting and ending with a letter or number."
  }
}

variable "force_destroy" {
  description = "Allow Terraform to delete the bucket even when it contains objects. Useful for ephemeral environments; keep false for production data."
  type        = bool
  default     = false
}

variable "kms_key_id" {
  description = "KMS key ID for bucket encryption. When null, S3-managed keys (AES256) are used; when set, aws:kms encryption with this key is used."
  type        = string
  default     = null
  nullable    = true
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
