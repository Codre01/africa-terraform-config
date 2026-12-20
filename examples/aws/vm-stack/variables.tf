variable "name" {
  description = "Name prefix for the stack (e.g. \"myapp-dev\"). Set per environment in environments/*.tfvars."
  type        = string
  default     = "myapp-dev"
}

variable "region" {
  description = "AWS region for the stack. Defaults to af-south-1 (Cape Town), nearest to Nigeria."
  type        = string
  default     = "af-south-1"
}

variable "az_count" {
  description = "Availability zones for subnets."
  type        = number
  default     = 2
}

variable "single_nat_gateway" {
  description = "One shared NAT gateway (cheaper) instead of one per AZ."
  type        = bool
  default     = true
}

variable "instance_type" {
  description = "EC2 instance type for the application tier."
  type        = string
  default     = "t3.micro"
}

variable "min_size" {
  description = "ASG minimum instances."
  type        = number
  default     = 1
}

variable "desired_capacity" {
  description = "ASG desired instances."
  type        = number
  default     = 1
}

variable "max_size" {
  description = "ASG maximum instances."
  type        = number
  default     = 2
}

variable "app_port" {
  description = "Application port."
  type        = number
  default     = 8080
}

variable "health_check_path" {
  description = "ALB health check path."
  type        = string
  default     = "/health"
}

variable "db_instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t3.micro"
}

variable "db_multi_az" {
  description = "RDS multi-AZ deployment."
  type        = bool
  default     = false
}

variable "db_deletion_protection" {
  description = "Protect the RDS instance from deletion."
  type        = bool
  default     = false
}

variable "db_skip_final_snapshot" {
  description = "Skip the final RDS snapshot on destroy."
  type        = bool
  default     = true
}

variable "enable_cloudtrail" {
  description = "Enable the CloudTrail trail. Account-level service: enable in ONE stack per account only."
  type        = bool
  default     = false
}

variable "enable_guardduty" {
  description = "Enable GuardDuty in this region."
  type        = bool
  default     = false
}

variable "alarm_notification_email" {
  description = "Email for alarm notifications. Null skips the subscription."
  type        = string
  default     = null
  nullable    = true
}

variable "tags" {
  description = "Required tags. Must include Environment, Project, and Owner; Region is auto-applied. See docs/tagging-strategy.md."
  type        = map(string)
  default     = {}

  validation {
    condition = alltrue([
      for k in ["Environment", "Project", "Owner"] : contains(keys(var.tags), k)
    ])
    error_message = "tags must include the keys Environment, Project, and Owner (see docs/tagging-strategy.md)."
  }
}
