variable "name" {
  description = "Name of the Elastic Beanstalk application (also used as a prefix for supporting resources)."
  type        = string

  validation {
    condition     = length(var.name) > 0 && length(var.name) <= 32
    error_message = "The name must be between 1 and 32 characters."
  }
}

variable "solution_stack_name" {
  description = "Elastic Beanstalk solution stack, e.g. \"64bit Amazon Linux 2023 v4.x running Python 3.12\". List available stacks with: aws elasticbeanstalk list-available-solution-stacks --region <region>"
  type        = string

  validation {
    condition     = length(var.solution_stack_name) > 0
    error_message = "The solution_stack_name must not be empty."
  }
}

variable "vpc_id" {
  description = "ID of the VPC. Use the network module's vpc_id output."
  type        = string
}

variable "subnet_ids" {
  description = "Subnet IDs for the environment's EC2 instances. Use the network module's private_subnet_ids output."
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 1
    error_message = "At least one subnet is required for the environment instances."
  }
}

variable "alb_subnet_ids" {
  description = "Subnet IDs for the environment's load balancer (LoadBalanced environments only). Use the network module's public_subnet_ids output."
  type        = list(string)
  default     = []
}

variable "environment_type" {
  description = "Environment tier capacity: LoadBalanced (HA, default) or SingleInstance (cheaper, single point of failure)."
  type        = string
  default     = "LoadBalanced"

  validation {
    condition     = contains(["LoadBalanced", "SingleInstance"], var.environment_type)
    error_message = "The environment_type must be LoadBalanced or SingleInstance."
  }
}

variable "instance_type" {
  description = "EC2 instance type for the environment instances."
  type        = string
  default     = "t3.micro"
}

variable "min_instances" {
  description = "Minimum instance count (LoadBalanced environments only)."
  type        = number
  default     = 2

  validation {
    condition     = var.min_instances >= 1
    error_message = "The min_instances must be at least 1."
  }
}

variable "max_instances" {
  description = "Maximum instance count (LoadBalanced environments only)."
  type        = number
  default     = 4

  validation {
    condition     = var.max_instances >= 1
    error_message = "The max_instances must be at least 1."
  }
}

variable "app_port" {
  description = "Port the application listens on. Exported to the environment as the PORT environment variable for the platform's reverse proxy."
  type        = number
  default     = 5000

  validation {
    condition     = var.app_port >= 1 && var.app_port <= 65535
    error_message = "The app_port must be between 1 and 65535."
  }
}

variable "health_check_path" {
  description = "HTTP path the load balancer uses for health checks."
  type        = string
  default     = "/"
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
