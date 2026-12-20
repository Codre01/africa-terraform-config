variable "name" {
  description = "Name prefix for both regional stacks."
  type        = string
  default     = "myapp-multiregion"
}

variable "primary_region" {
  description = "Primary AWS region. Defaults to af-south-1 (Cape Town), the AWS region nearest Nigeria."
  type        = string
  default     = "af-south-1"
}

variable "failover_region" {
  description = "Failover AWS region. Defaults to eu-west-1 (Ireland)."
  type        = string
  default     = "eu-west-1"
}

variable "domain_name" {
  description = "Domain for Route 53 DNS failover (e.g. \"example.com\"). When null, no hosted zone or records are created and both ALB DNS names are output instead. You must own the domain and delegate it to the zone's name servers."
  type        = string
  default     = null
  nullable    = true
}

variable "app_port" {
  description = "Application port; must match between both regional stacks."
  type        = number
  default     = 8080
}

variable "health_check_path" {
  description = "HTTP path used by the ALB health checks and the Route 53 health check."
  type        = string
  default     = "/health"
}

variable "instance_type" {
  description = "EC2 instance type for both regional stacks."
  type        = string
  default     = "t3.micro"
}

variable "tags" {
  description = "Required tags. Must include Environment, Project, and Owner; the Region tag is applied automatically per stack. See docs/tagging-strategy.md."
  type        = map(string)
  default     = {}

  validation {
    condition = alltrue([
      for k in ["Environment", "Project", "Owner"] : contains(keys(var.tags), k)
    ])
    error_message = "tags must include the keys Environment, Project, and Owner (see docs/tagging-strategy.md)."
  }
}
