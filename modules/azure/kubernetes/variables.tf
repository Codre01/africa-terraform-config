variable "name" {
  description = "Name of the AKS cluster (also used as the DNS prefix and a prefix for supporting resources)."
  type        = string

  validation {
    condition     = length(var.name) > 0 && length(var.name) <= 32
    error_message = "The name must be between 1 and 32 characters."
  }
}

variable "resource_group_name" {
  description = "Name of the resource group. Use the network module's resource_group_name output."
  type        = string
}

variable "location" {
  description = "Azure region for all resources. Use the network module's location output."
  type        = string
}

variable "subnet_id" {
  description = "ID of the subnet for the node pool. Use the network module's private_subnet_id output. With Azure CNI, pod IPs are assigned from this subnet, so size it for nodes + pods."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version for the cluster. When null, AKS uses its current default supported version — recommended, since supported versions change frequently. Run 'az aks get-versions --location <region>' to list options."
  type        = string
  default     = null
  nullable    = true
}

variable "node_vm_size" {
  description = "VM size for the system node pool."
  type        = string
  default     = "Standard_DS2_v2"
}

variable "node_count" {
  description = "Node count when enable_auto_scaling is false."
  type        = number
  default     = 2

  validation {
    condition     = var.node_count >= 1
    error_message = "The node_count must be at least 1."
  }
}

variable "enable_auto_scaling" {
  description = "Enable autoscaling on the system node pool (uses node_min_count/node_max_count instead of node_count)."
  type        = bool
  default     = false
}

variable "node_min_count" {
  description = "Minimum nodes when autoscaling is enabled."
  type        = number
  default     = 2

  validation {
    condition     = var.node_min_count >= 1
    error_message = "The node_min_count must be at least 1."
  }
}

variable "node_max_count" {
  description = "Maximum nodes when autoscaling is enabled."
  type        = number
  default     = 4

  validation {
    condition     = var.node_max_count >= 1
    error_message = "The node_max_count must be at least 1."
  }
}

variable "node_zones" {
  description = "Availability zones for the node pool, e.g. [1, 2, 3] in southafricanorth. Null deploys a regional node pool."
  type        = list(number)
  default     = null
  nullable    = true
}

variable "network_plugin" {
  description = "Network plugin: azure (Azure CNI, default — pods get VNet IPs) or kubenet."
  type        = string
  default     = "azure"

  validation {
    condition     = contains(["azure", "kubenet"], var.network_plugin)
    error_message = "The network_plugin must be azure or kubenet."
  }
}

variable "network_policy" {
  description = "Network policy enforcement: azure or calico. Requires network_plugin = azure."
  type        = string
  default     = "azure"

  validation {
    condition     = contains(["azure", "calico"], var.network_policy)
    error_message = "The network_policy must be azure or calico."
  }
}

variable "log_analytics_workspace_id" {
  description = "ID of a Log Analytics workspace. When set, the AKS monitoring addon (OMS agent) is enabled; when null, monitoring is disabled."
  type        = string
  default     = null
  nullable    = true
}

variable "tags" {
  description = "Required tags. Must include Environment, Project, and Owner; the Region tag is applied automatically from location. See docs/tagging-strategy.md."
  type        = map(string)
  default     = {}

  validation {
    condition = alltrue([
      for k in ["Environment", "Project", "Owner"] : contains(keys(var.tags), k)
    ])
    error_message = "tags must include the keys Environment, Project, and Owner (see docs/tagging-strategy.md)."
  }
}
