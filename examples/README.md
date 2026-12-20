# Examples

Ready-to-deploy stacks that wire the modules in `../../modules` together.
Each stack is a single parameterized configuration with per-environment
variable files — no duplicated directories.

## Layout pattern

Every stack follows the same structure:

```
<stack>/
├── backend.tf               # Partial backend config (s3 / azurerm)
├── providers.tf
├── variables.tf             # Validated inputs; secrets are sensitive
├── main.tf                  # Module wiring
├── outputs.tf
├── README.md
└── environments/
    ├── dev.tfvars           # Environment sizing and feature flags
    ├── staging.tfvars
    ├── prod.tfvars
    ├── dev.backend.hcl      # Remote state location per environment
    ├── staging.backend.hcl
    └── prod.backend.hcl
```

## Stacks

| Path | Cloud | Contents |
|---|---|---|
| `aws/vm-stack` | AWS | VPC + EC2/ASG/ALB + RDS PostgreSQL + S3 + CloudWatch alarms |
| `aws/kubernetes-stack` | AWS | VPC + EKS (managed node groups, IRSA) |
| `aws/state-bootstrap` | AWS | S3 state bucket + DynamoDB lock table (run once per account) |
| `aws/multi-region` | AWS | Multi-region failover: af-south-1 primary + eu-west-1, Route 53 health checks |
| `azure/vm-stack` | Azure | VNet + VMSS/Load Balancer + PostgreSQL flexible server (private access) + Log Analytics |
| `azure/kubernetes-stack` | Azure | VNet + AKS (Azure CNI, workload identity) + Log Analytics |
| `azure/paas-stack` | Azure | VNet + App Service (VNet integration) + Storage account (private endpoint) |
| `azure/state-bootstrap` | Azure | State storage account + container (run once per subscription) |
| `azure/multi-region` | Azure | Multi-region failover: South Africa North primary + West Europe, Traffic Manager |

## Usage

Local state (fastest way to try a stack):

```bash
cd aws/vm-stack            # or any stack directory
terraform init -backend=false
terraform apply -var-file=environments/dev.tfvars
```

Remote state (team/CI usage):

```bash
# 1. Once per cloud account/subscription:
cd aws/state-bootstrap     # or azure/state-bootstrap
terraform init -backend=false && terraform apply

# 2. Per stack, per environment:
cd ../vm-stack
terraform init -backend-config=environments/dev.backend.hcl
terraform apply -var-file=environments/dev.tfvars
```

Edit the `*.backend.hcl` files to match the names output by the
state-bootstrap stack.

## Secrets

Sensitive inputs (SSH keys, database passwords, notification emails) are
never stored in the committed tfvars files. Supply them via `TF_VAR_*`
environment variables or a gitignored secrets file:

```bash
export TF_VAR_admin_ssh_key="ssh-ed25519 AAAA..."
export TF_VAR_db_administrator_password="..."
```

## Conventions

- Regions default to the ones nearest Nigeria (`af-south-1`,
  `southafricanorth`) and are always overridable.
- Every stack enforces the required tags (`Environment`, `Project`, `Owner`);
  `Region` is applied automatically. See `../../docs/tagging-strategy.md`.
- Subscription/account-level services (CloudTrail, Defender for Cloud) are
  off by default and documented as "enable in one stack only".
