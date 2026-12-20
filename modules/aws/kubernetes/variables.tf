variable "name" {
  description = "Name of the EKS cluster (also used as a prefix for supporting resources)."
  type        = string

  validation {
    condition     = length(var.name) > 0 && length(var.name) <= 32
    error_message = "The name must be between 1 and 32 characters."
  }
}

variable "subnet_ids" {
  description = "Subnet IDs for the EKS control plane ENIs and the managed node group. Use the network module's private_subnet_ids output."
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 2
    error_message = "EKS requires subnets in at least two availability zones."
  }
}

variable "kubernetes_version" {
  description = "Kubernetes version for the cluster and node group. As of December 2026, versions 1.35-1.37 are under standard support on EKS."
  type        = string
  default     = "1.36"
}

variable "endpoint_private_access" {
  description = "Enable the private VPC endpoint for the Kubernetes API server."
  type        = bool
  default     = true
}

variable "endpoint_public_access" {
  description = "Enable the public endpoint for the Kubernetes API server. Set to false for fully private clusters (requires VPN/Direct Connect for administration)."
  type        = bool
  default     = true
}

variable "enabled_log_types" {
  description = "Control plane log types to ship to CloudWatch."
  type        = list(string)
  default     = ["api", "audit", "authenticator", "controllerManager", "scheduler"]
}

variable "node_instance_types" {
  description = "EC2 instance types for the managed node group."
  type        = list(string)
  default     = ["t3.medium"]
}

variable "node_capacity_type" {
  description = "Capacity type for the managed node group."
  type        = string
  default     = "ON_DEMAND"

  validation {
    condition     = contains(["ON_DEMAND", "SPOT"], var.node_capacity_type)
    error_message = "The node_capacity_type must be ON_DEMAND or SPOT."
  }
}

variable "node_ami_type" {
  description = "AMI type for the managed node group."
  type        = string
  default     = "AL2023_x86_64_STANDARD"
}

variable "node_min_size" {
  description = "Minimum number of nodes."
  type        = number
  default     = 2

  validation {
    condition     = var.node_min_size >= 1
    error_message = "The node_min_size must be at least 1."
  }
}

variable "node_desired_size" {
  description = "Desired number of nodes."
  type        = number
  default     = 2

  validation {
    condition     = var.node_desired_size >= 1
    error_message = "The node_desired_size must be at least 1."
  }
}

variable "node_max_size" {
  description = "Maximum number of nodes."
  type        = number
  default     = 4

  validation {
    condition     = var.node_max_size >= 1
    error_message = "The node_max_size must be at least 1."
  }
}

variable "enable_irsa" {
  description = "Create an IAM OIDC provider for the cluster, enabling IAM Roles for Service Accounts (IRSA)."
  type        = bool
  default     = true
}

variable "addon_versions" {
  description = "Map of core addon name (vpc-cni, kube-proxy, coredns) to a pinned version. Addons not listed here get the AWS default version compatible with the cluster's Kubernetes version."
  type        = map(string)
  default     = {}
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
