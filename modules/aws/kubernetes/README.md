# AWS Kubernetes Module (EKS)

Managed Kubernetes on AWS: an EKS cluster with a managed node group running in
private subnets, IRSA enabled for pod-level IAM, and the core addons (VPC CNI,
kube-proxy, CoreDNS) installed at their most recent compatible versions.
Designed to wire directly into the outputs of the
[network module](../network).

## Features

- EKS cluster with private and (optionally) public API endpoints
- Managed node group on Amazon Linux 2023, on-demand or spot
- Control plane logging to CloudWatch (all five log types by default)
- IRSA: IAM OIDC provider created automatically (`enable_irsa`, default true)
- Core addons (`vpc-cni`, `kube-proxy`, `coredns`); pin versions via
  `addon_versions`, otherwise AWS installs the default compatible with the
  cluster's Kubernetes version
- Kubernetes version default `1.36` (standard support as of December 2026;
  1.35-1.37 are supported)

## Usage

```hcl
provider "aws" {
  region = "af-south-1" # Cape Town — nearest AWS region to Nigeria
}

module "network" {
  source = "git::https://github.com/Codre01/africa-terraform-config.git//modules/aws/network"

  name = "myapp-prod"
}

module "kubernetes" {
  source = "git::https://github.com/Codre01/africa-terraform-config.git//modules/aws/kubernetes"

  name       = "myapp-prod"
  subnet_ids = module.network.private_subnet_ids

  kubernetes_version = "1.36"
  node_instance_types = ["t3.medium"]
  node_min_size       = 2
  node_max_size       = 6

  tags = {
    Environment = "prod"
    Project     = "myapp"
    Owner       = "team@example.com"
  }
}
```

For local development against this repository, use relative paths
(`source = "../../../../modules/aws/kubernetes"`).

After applying, configure kubectl:

```bash
aws eks update-kubeconfig --region af-south-1 --name myapp-prod
```

## Cost notes

- The EKS control plane is billed hourly per cluster (~$0.10/hour in most
  regions; verify `af-south-1` pricing) plus CloudWatch log ingestion for the
  enabled log types.
- Nodes are plain EC2 billing; spot capacity (`node_capacity_type = "SPOT"`)
  cuts node cost significantly for fault-tolerant workloads.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | required | Cluster name (1-32 chars) |
| `subnet_ids` | `list(string)` | required | Private subnets, min 2 AZs (network module `private_subnet_ids`) |
| `kubernetes_version` | `string` | `"1.36"` | Kubernetes version |
| `endpoint_private_access` | `bool` | `true` | Private API server endpoint |
| `endpoint_public_access` | `bool` | `true` | Public API server endpoint |
| `enabled_log_types` | `list(string)` | all five | Control plane log types |
| `node_instance_types` | `list(string)` | `["t3.medium"]` | Node instance types |
| `node_capacity_type` | `string` | `"ON_DEMAND"` | `ON_DEMAND` or `SPOT` |
| `node_ami_type` | `string` | `"AL2023_x86_64_STANDARD"` | Node AMI type |
| `node_min_size` / `node_desired_size` / `node_max_size` | `number` | `2` / `2` / `4` | Node group sizing |
| `enable_irsa` | `bool` | `true` | Create the IAM OIDC provider for IRSA |
| `addon_versions` | `map(string)` | `{}` | Pinned versions for core addons; unlisted addons get the AWS default |
| `tags` | `map(string)` | `{}` | Required: Environment, Project, Owner (Region auto-applied) |

## Outputs

| Name | Description |
|---|---|
| `cluster_name` / `cluster_arn` | Cluster name and ARN |
| `cluster_endpoint` | Kubernetes API server endpoint |
| `cluster_certificate_authority_data` | CA data for kubectl (sensitive) |
| `cluster_security_group_id` | Cluster ENI security group ID |
| `cluster_oidc_issuer_url` | OIDC issuer URL for IRSA trust policies |
| `oidc_provider_arn` | IAM OIDC provider ARN (null when IRSA disabled) |
| `node_role_arn` | Node group IAM role ARN |
| `node_group_id` | Managed node group ID |

## Requirements

| Name | Version |
|---|---|
| terraform | `~> 1.17.0` |
| aws provider | `~> 6.75` |
| tls provider | `~> 4.0` (IRSA certificate thumbprint) |
