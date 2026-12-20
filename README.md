# Africa Terraform Config

Open source Terraform modules and example stacks for hosting applications in
Nigeria and across Africa on **AWS** and **Azure**.

Neither cloud operates a region in Nigeria today, so this project defaults to
the closest regions — AWS `af-south-1` (Cape Town) and Azure South Africa
North (Johannesburg) — while keeping every region a module input for
multi-region and failover designs. See
[docs/regions.md](docs/regions.md) for the region selection guide and
[docs/multi-region.md](docs/multi-region.md) for latency measurements and
failover patterns.

## What's inside

- **14 modules** (`modules/aws/*`, `modules/azure/*`) — network, compute
  (VM / Kubernetes / PaaS), database, storage, and monitoring for each cloud,
  with secure defaults: encryption on, public access off unless required,
  least-privilege IAM, and validated inputs.
- **9 example stacks** (`examples/`) — deployable dev / staging / prod
  environments per cloud, plus multi-region failover examples and remote
  state bootstrap.
- **Terratest suites** (`tests/`) — deployment tests for the network and
  compute modules, run in CI.
- **CI/CD pipelines** (`.github/workflows/`) — fmt, validate, tflint, tfsec,
  Checkov, OIDC-federated plan-on-PR, and tag-driven releases.
- **Guides** (`docs/`) — region selection, cost notes, multi-region &
  failover, encryption baseline, IAM/RBAC baseline, tagging strategy,
  CI/CD setup, and testing.

## Architecture

### AWS VM stack

```
                        Internet
                            |
                    +-------v--------+
                    |  Application   |
                    |  Load Balancer |  public subnets (multi-AZ)
                    +-------+--------+
                            |
              +-------------+--------------+
              |  Auto Scaling Group (EC2)  |  private subnets
              |  app tier security group   |
              +-------------+--------------+
                            |
                    +-------v--------+
                    |  RDS (multi-AZ)|  database subnets
                    |  db security   |
                    |  group         |
                    +----------------+

  Outbound: NAT gateway (single or per-AZ)  ·  S3 bucket (versioned, encrypted)
  Auditing: CloudTrail + GuardDuty (optional) · CloudWatch alarms + dashboard
```

### Azure VM stack

```
                        Internet
                            |
                    +-------v--------+
                    | Standard Load  |
                    | Balancer +     |  public subnet
                    | public IP      |
                    +-------+--------+
                            |
              +-------------+--------------+
              | VM Scale Set (Linux)       |  private subnet
              | app NSG + app ASG          |
              +-------------+--------------+
                            |
                    +-------v-------------+
                    | PostgreSQL/MySQL    |  delegated subnet
                    | flexible server     |  (private access only)
                    | private DNS zone    |
                    +---------------------+

  Outbound: NAT gateway  ·  Storage account (optional private endpoint)
  Auditing: Log Analytics + Activity Log · Defender for Cloud (optional)
```

Kubernetes stacks replace the compute tier with EKS (AWS) or AKS (Azure);
PaaS stacks use Elastic Beanstalk (AWS) or App Service with regional VNet
integration (Azure). All stacks share the same network foundation: public,
private (application), and isolated database subnets across availability
zones.

## Quick start

### AWS

```bash
# 1. Deploy the dev VM stack (local state)
cd examples/aws/vm-stack
terraform init -backend=false
terraform apply -var-file=environments/dev.tfvars

# 2. Or the Kubernetes stack
cd examples/aws/kubernetes-stack
terraform init -backend=false
terraform apply -var-file=environments/dev.tfvars
aws eks update-kubeconfig --region af-south-1 --name myapp-dev
```

### Azure

```bash
# 1. Deploy the dev VM stack (local state)
cd examples/azure/vm-stack
export TF_VAR_admin_ssh_key="ssh-ed25519 AAAA..."           # required
export TF_VAR_db_administrator_password="choose-a-strong-one" # required
terraform init -backend=false
terraform apply -var-file=environments/dev.tfvars

# 2. Or the PaaS stack (App Service + private storage)
cd examples/azure/paas-stack
terraform init -backend=false
terraform apply -var-file=environments/dev.tfvars
```

Every stack follows the same pattern: one parameterized configuration with
`environments/{dev,staging,prod}.tfvars` for sizing and
`environments/*.backend.hcl` for remote state. See
[examples/README.md](examples/README.md) for the full index, and
[docs/testing.md](docs/testing.md) before running the Terratest suites (they
deploy real, billable resources).

### Remote state

```bash
# Once per cloud account/subscription:
cd examples/aws/state-bootstrap      # or examples/azure/state-bootstrap
terraform init -backend=false && terraform apply

# Then per stack:
cd examples/aws/vm-stack
terraform init -backend-config=environments/dev.backend.hcl
```

## Modules

### AWS (`modules/aws/`)

| Module | Purpose |
|---|---|
| `network` | Multi-AZ VPC, public/private/database subnets, IGW, NAT (single or per-AZ), tiered security groups, optional S3/SSM VPC endpoints |
| `compute-vm` | EC2 Auto Scaling Group behind an internet-facing ALB, IAM instance profile, user-data templating |
| `kubernetes` | EKS cluster, managed node group in private subnets, IRSA, core addons |
| `paas` | Elastic Beanstalk environment wired into the VPC |
| `database` | RDS PostgreSQL/MySQL, multi-AZ, encryption at rest, credentials in Secrets Manager |
| `storage` | S3 bucket: versioning, encryption, public access blocked, TLS-deny policy |
| `monitoring` | CloudTrail, optional GuardDuty, SNS alarm topic, baseline CloudWatch alarms + dashboard |

### Azure (`modules/azure/`)

| Module | Purpose |
|---|---|
| `network` | Resource group, VNet with public/private/database subnets, tiered NSGs + ASGs, NAT gateway, private DNS zones |
| `compute-vm` | Linux VM scale set behind a Standard load balancer, managed identity |
| `kubernetes` | AKS cluster, Azure CNI, workload identity, optional Log Analytics integration |
| `paas` | App Service plan + Linux web app with regional VNet integration |
| `database` | PostgreSQL/MySQL flexible server, optional private access via delegated subnet + private DNS |
| `storage` | Storage account: TLS 1.2+, HTTPS only, soft delete, optional private endpoint |
| `monitoring` | Log Analytics workspace, Activity Log streaming, optional Defender for Cloud |

Each module has its own `README.md` with inputs, outputs, and usage examples.
Modules wire together through outputs — see `examples/*/vm-stack/main.tf` for
canonical wiring.

## Examples

| Path | Contents |
|---|---|
| `examples/aws/vm-stack` | Full VM stack: network + EC2/ASG/ALB + RDS + S3 + monitoring |
| `examples/aws/kubernetes-stack` | Network + EKS |
| `examples/aws/state-bootstrap` | S3 state bucket + DynamoDB lock table |
| `examples/aws/multi-region` | af-south-1 primary + eu-west-1 failover with Route 53 health checks |
| `examples/azure/vm-stack` | Network + VMSS/LB + private PostgreSQL + Log Analytics |
| `examples/azure/kubernetes-stack` | Network + Log Analytics + AKS |
| `examples/azure/paas-stack` | App Service (VNet integration) + storage with private endpoint |
| `examples/azure/state-bootstrap` | State storage account + container (blob lease locking) |
| `examples/azure/multi-region` | South Africa North primary + West Europe failover with Traffic Manager |

## Documentation

| Guide | Contents |
|---|---|
| [docs/regions.md](docs/regions.md) | Region selection guide for Nigerian workloads |
| [docs/cost.md](docs/cost.md) | Cost notes and optimization tips per module and stack |
| [docs/multi-region.md](docs/multi-region.md) | Latency from Nigeria, DNS failover (Route 53 / Traffic Manager), failover checklist |
| [docs/encryption-baseline.md](docs/encryption-baseline.md) | Encryption defaults enforced across all modules |
| [docs/iam-rbac-baseline.md](docs/iam-rbac-baseline.md) | Least-privilege IAM/RBAC baseline |
| [docs/tagging-strategy.md](docs/tagging-strategy.md) | Required tags and enforcement |
| [docs/ci-cd.md](docs/ci-cd.md) | Pipeline reference, OIDC setup, branch protection |
| [docs/testing.md](docs/testing.md) | Terratest suites, CI behavior, coverage |

## Versions

- Terraform: see [`.terraform-version`](.terraform-version) (1.17.x)
- AWS provider: `~> 6.75`
- AzureRM provider: `~> 5.16`
- TLS provider: `~> 4.0` (used by the AWS kubernetes module for IRSA)

Versioning follows [Semantic Versioning](CHANGELOG.md#versioning); releases
are cut by pushing a `vX.Y.Z` tag (see
[docs/ci-cd.md](docs/ci-cd.md#releaseyml--tag-driven-releases)).

## Security

Report vulnerabilities via [SECURITY.md](SECURITY.md). The CI pipeline runs
tfsec (blocking on HIGH+) and Checkov on every pull request; intentional
deviations are documented with inline ignores.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Development is tracked phase-by-phase
in [PLAN.md](PLAN.md).

## License

[MIT](LICENSE)
