variable "name" {
  description = "Name prefix used for all resources (e.g. \"myapp-prod\")."
  type        = string

  validation {
    condition     = length(var.name) > 0 && length(var.name) <= 32
    error_message = "The name must be between 1 and 32 characters."
  }
}

variable "vpc_id" {
  description = "ID of the VPC. Use the network module's vpc_id output."
  type        = string
}

variable "subnet_ids" {
  description = "Subnet IDs for the Auto Scaling Group instances. Use the network module's private_subnet_ids output."
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 1
    error_message = "At least one subnet is required for the Auto Scaling Group."
  }
}

variable "alb_subnet_ids" {
  description = "Subnet IDs for the load balancer, which requires at least two availability zones. Use the network module's public_subnet_ids output."
  type        = list(string)

  validation {
    condition     = length(var.alb_subnet_ids) >= 2
    error_message = "An application load balancer requires subnets in at least two availability zones."
  }
}

variable "app_security_group_id" {
  description = "Security group ID for the instances. Use the network module's app_security_group_id output."
  type        = string
}

variable "web_security_group_id" {
  description = "Security group ID for the load balancer. Use the network module's web_security_group_id output."
  type        = string
}

variable "ami_id" {
  description = "AMI ID for the instances. When null, the latest Amazon Linux 2023 x86_64 AMI is looked up automatically."
  type        = string
  default     = null
  nullable    = true
}

variable "instance_type" {
  description = "EC2 instance type for the Auto Scaling Group."
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "EC2 key pair name for SSH access. Leave null to disable direct SSH; Session Manager access still works via the attached SSM policy."
  type        = string
  default     = null
  nullable    = true
}

variable "min_size" {
  description = "Minimum number of instances in the Auto Scaling Group."
  type        = number
  default     = 2

  validation {
    condition     = var.min_size >= 1
    error_message = "The min_size must be at least 1."
  }
}

variable "desired_capacity" {
  description = "Desired number of instances in the Auto Scaling Group."
  type        = number
  default     = 2

  validation {
    condition     = var.desired_capacity >= 1
    error_message = "The desired_capacity must be at least 1."
  }
}

variable "max_size" {
  description = "Maximum number of instances in the Auto Scaling Group."
  type        = number
  default     = 4

  validation {
    condition     = var.max_size >= 1
    error_message = "The max_size must be at least 1."
  }
}

variable "app_port" {
  description = "Port the application listens on. Must match the app_port given to the network module so the app tier security group allows traffic."
  type        = number
  default     = 8080

  validation {
    condition     = var.app_port >= 1 && var.app_port <= 65535
    error_message = "The app_port must be between 1 and 65535."
  }
}

variable "health_check_path" {
  description = "HTTP path the load balancer uses for target group health checks."
  type        = string
  default     = "/health"
}

variable "certificate_arn" {
  description = "ACM certificate ARN for HTTPS. When set, the load balancer listens on 443 and redirects HTTP to HTTPS; when null, it serves plain HTTP on port 80."
  type        = string
  default     = null
  nullable    = true
}

variable "user_data_template_file" {
  description = "Path to a custom user-data template file, rendered with templatefile(). Available variables: name, app_port, health_check_path, plus anything in user_data_vars. When null, a default template that starts a minimal HTTP server is used."
  type        = string
  default     = null
  nullable    = true
}

variable "user_data_vars" {
  description = "Extra variables passed to the user-data template."
  type        = map(string)
  default     = {}
}

variable "additional_policy_arns" {
  description = "Additional IAM policy ARNs to attach to the instance role. The AmazonSSMManagedInstanceCore policy is always attached."
  type        = list(string)
  default     = []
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
