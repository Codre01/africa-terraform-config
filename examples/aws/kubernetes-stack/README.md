# AWS Kubernetes Stack Example

An EKS-based application stack on AWS: network module (VPC, multi-AZ subnets,
NAT) plus the kubernetes module (EKS cluster, managed node group, IRSA, core
addons).

## Usage

```bash
cd examples/aws/kubernetes-stack
terraform init -backend=false
terraform apply -var-file=environments/dev.tfvars

# Configure kubectl (command also printed as an output):
aws eks update-kubeconfig --region af-south-1 --name myapp-dev
kubectl get nodes
```

## Environments

| File | Nodes | NAT |
|---|---|---|
| `environments/dev.tfvars` | 1-3 x t3.medium | single |
| `environments/staging.tfvars` | 2-6 x t3.large | single |
| `environments/prod.tfvars` | 3-12 x m6i.large, 3 AZs | per AZ |

Remote state works exactly as in `../vm-stack`: bootstrap the bucket with
`../state-bootstrap`, then `terraform init -backend-config=environments/dev.backend.hcl`.

## Notes

- Worker nodes run in the private subnets; the cluster endpoint is public by
  default (set `endpoint_private_access` / `endpoint_public_access` in the
  module for stricter setups).
- IRSA is enabled by default; use the `oidc_provider_arn` output when
  annotating service accounts.
- EKS control plane pricing applies per cluster per hour — keep dev clusters
  destroyed when not in use.
