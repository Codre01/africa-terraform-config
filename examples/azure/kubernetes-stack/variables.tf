variable "name" {
  description = "Name prefix for the stack (e.g. \"myapp-dev\")."
  type        = string
  default     = "myapp-dev"

  validation {
    condition     = length(var.name) > 0 && length(var.name) <= 32
    error_message = "The name must be between 1 and 32 characters."
  }
}

variable "location" {
  description = "Azure region. Defaults to South Africa North (Johannesburg), nearest to Nigeria."
  type        = string
  default     = "southafricanorth"
}

variable "kubernetes_version" {
  description = "AKS Kubernetes version. Null uses the module/region default."
  type        = string
  default     = null
  nullable    = true
}

variable "node_vm_size" {
  description = "VM size for the node pool."
  type        = string
  default     = "Standard_B2s"
}

variable "node_count" {
  description = "Initial node count."
  type        = number
  default     = 2
}

variable "enable_auto_scaling" {
  description = "Enable cluster autoscaler on the node pool."
  type        = bool
  default     = false
}

variable "node_min_count" {
  description = "Autoscaler minimum nodes (used when enable_auto_scaling is true)."
  type        = number
  default     = 1
}

variable "node_max_count" {
  description = "Autoscaler maximum nodes (used when enable_auto_scaling is true)."
  type        = number
  default     = 5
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
