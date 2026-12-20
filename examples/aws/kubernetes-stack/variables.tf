variable "name" {
  description = "Name prefix for the stack (e.g. \"myapp-dev\")."
  type        = string
  default     = "myapp-dev"
}

variable "region" {
  description = "AWS region. Defaults to af-south-1 (Cape Town), nearest to Nigeria."
  type        = string
  default     = "af-south-1"
}

variable "az_count" {
  description = "Availability zones for subnets and node groups."
  type        = number
  default     = 2
}

variable "single_nat_gateway" {
  description = "One shared NAT gateway (cheaper) instead of one per AZ."
  type        = bool
  default     = true
}

variable "kubernetes_version" {
  description = "EKS cluster version. Null uses the module default."
  type        = string
  default     = null
  nullable    = true
}

variable "node_instance_types" {
  description = "EC2 instance types for the managed node group."
  type        = list(string)
  default     = ["t3.medium"]
}

variable "node_min_size" {
  description = "Node group minimum size."
  type        = number
  default     = 1
}

variable "node_desired_size" {
  description = "Node group desired size."
  type        = number
  default     = 2
}

variable "node_max_size" {
  description = "Node group maximum size."
  type        = number
  default     = 4
}

variable "tags" {
  description = "Required tags. Must include Environment, Project, and Owner; Region is auto-applied."
  type        = map(string)
  default     = {}

  validation {
    condition = alltrue([
      for k in ["Environment", "Project", "Owner"] : contains(keys(var.tags), k)
    ])
    error_message = "tags must include the keys Environment, Project, and Owner (see docs/tagging-strategy.md)."
  }
}
