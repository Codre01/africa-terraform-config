variable "name" {
  description = "Name prefix used for all resources (e.g. \"myapp-prod\")."
  type        = string

  validation {
    condition     = length(var.name) > 0 && length(var.name) <= 32
    error_message = "The name must be between 1 and 32 characters."
  }
}

variable "enable_cloudtrail" {
  description = "Create a multi-region CloudTrail trail logging to S3 and CloudWatch Logs."
  type        = bool
  default     = true
}

variable "cloudtrail_log_retention_days" {
  description = "Retention in days for the CloudTrail CloudWatch log group."
  type        = number
  default     = 90
}

variable "enable_guardduty" {
  description = "Enable Amazon GuardDuty threat detection in this region."
  type        = bool
  default     = false
}

variable "alarm_notification_email" {
  description = "Email address subscribed to the alarm SNS topic. Null creates the topic without subscribers."
  type        = string
  default     = null
  nullable    = true
}

variable "alb_arn_suffix" {
  description = "ALB ARN suffix (e.g. \"app/myapp-alb/1234...\") from the compute-vm module's alb_arn_suffix output. Enables the ALB 5xx alarm and dashboard widget."
  type        = string
  default     = null
  nullable    = true
}

variable "asg_name" {
  description = "Auto Scaling Group name from the compute-vm module's asg_name output. Enables the EC2 CPU alarm and dashboard widget."
  type        = string
  default     = null
  nullable    = true
}

variable "db_instance_identifier" {
  description = "RDS instance identifier from the database module's identifier output. Enables RDS CPU and free-storage alarms and dashboard widgets."
  type        = string
  default     = null
  nullable    = true
}

variable "rds_cpu_threshold" {
  description = "CPU utilization percentage that triggers the RDS CPU alarm."
  type        = number
  default     = 80
}

variable "rds_free_storage_threshold_bytes" {
  description = "Free storage in bytes below which the RDS storage alarm fires (default 5 GiB)."
  type        = number
  default     = 5367709120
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
