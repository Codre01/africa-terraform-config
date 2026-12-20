# Africa Terraform Config — Development Plan

Open source Terraform configuration templates for hosting applications in Nigeria and across Africa on **AWS** and **Azure**.

## 1. Project Decisions

| Decision | Outcome |
|---|---|
| Repository structure | Single monorepo containing both AWS and Azure modules |
| Region strategy | Multi-region design; defaults to the regions nearest Nigeria, all regions overridable via variables |
| Hosting models | Three module families per cloud: virtual machines, Kubernetes, PaaS |
| Scope | Full application stack (network, compute, data, monitoring) plus CI/CD pipelines |
| License | MIT |
| Git workflow | One clean commit per completed phase; no attribution or co-author trailers |

## 2. Region Strategy

Neither AWS nor Azure operates a region in Nigeria today. The template defaults to the closest regions and keeps every region configurable:

| Cloud | Primary (nearest Nigeria) | Secondary / failover options |
|---|---|---|
| AWS | `af-south-1` (Cape Town) | `eu-west-1` (Ireland) |
| Azure | South Africa North (Johannesburg) | South Africa West (Cape Town), West Europe |

- Regions are always module inputs (variables), never hardcoded.
- Multi-AZ by default; multi-region failover patterns delivered in Phase 7.
- Latency from Nigerian population centers (Lagos, Abuja, Kano) to each region is documented in Phase 7.

## 3. Planned Repository Layout

```
africa-terraform-config/
├── PLAN.md                     # This document
├── LICENSE                     # MIT
├── README.md
├── CONTRIBUTING.md
├── CHANGELOG.md
├── modules/
│   ├── aws/
│   │   ├── network/            # VPC, subnets, NAT, security groups
│   │   ├── compute-vm/         # EC2 + ASG + ALB
│   │   ├── kubernetes/         # EKS
│   │   ├── paas/               # Elastic Beanstalk / App Runner
│   │   ├── database/           # RDS / Aurora
│   │   ├── storage/            # S3
│   │   └── monitoring/         # CloudWatch, CloudTrail
│   └── azure/
│       ├── network/            # VNet, subnets, NSGs, NAT
│       ├── compute-vm/         # VMSS + Load Balancer
│       ├── kubernetes/         # AKS
│       ├── paas/               # App Service
│       ├── database/           # Azure Database for PostgreSQL/MySQL
│       ├── storage/            # Storage accounts / Blob
│       └── monitoring/         # Azure Monitor, Log Analytics
├── examples/
│   ├── aws/                    # dev / staging / prod stacks
│   └── azure/                  # dev / staging / prod stacks
├── tests/                      # Terratest suites
├── docs/                       # Guides (regions, cost, failover)
└── .github/workflows/          # CI/CD pipelines
```

## 4. Phases and Tickets

### Phase 0 — Project Foundation

- [ ] 0.1 Initialize git repository (`main` branch), root `.gitignore` for Terraform artifacts
- [ ] 0.2 Add MIT `LICENSE`
- [ ] 0.3 Add `README.md` skeleton (vision, quick-start placeholder, link to this plan)
- [ ] 0.4 Add `CONTRIBUTING.md` (branch naming, commit style, PR process)
- [ ] 0.5 Pin Terraform and provider versions (`required_version`, `required_providers`)
- [ ] 0.6 Create directory skeleton (`modules/`, `examples/`, `tests/`, `docs/`, `.github/`)

### Phase 1 — AWS Network Module (`modules/aws/network`)

- [ ] 1.1 VPC with DNS support; public/private/database subnets across multiple AZs
- [ ] 1.2 Internet gateway, NAT gateway (single vs per-AZ option), route tables
- [ ] 1.3 Baseline security groups (web, app, database tiers)
- [ ] 1.4 Optional VPC endpoints (S3, SSM) for private connectivity
- [ ] 1.5 `variables.tf` with validation, `outputs.tf`, module `README.md`
- [ ] 1.6 `terraform fmt` / `validate` clean

### Phase 2 — Azure Network Module (`modules/azure/network`)

- [ ] 2.1 Resource group, VNet, public/private/database subnets across availability zones
- [ ] 2.2 Baseline NSGs (web, app, database tiers) with association rules
- [ ] 2.3 NAT gateway / outbound rules, route tables
- [ ] 2.4 Private DNS zones for PaaS and private endpoints
- [ ] 2.5 `variables.tf` with validation, `outputs.tf`, module `README.md`
- [ ] 2.6 `terraform fmt` / `validate` clean

### Phase 3 — AWS Compute Modules

- [ ] 3.1 `modules/aws/compute-vm`: EC2 + Auto Scaling Group + ALB, IAM instance profile, user-data templating
- [ ] 3.2 `modules/aws/kubernetes`: EKS cluster + managed node groups, IRSA, core addons
- [ ] 3.3 `modules/aws/paas`: Elastic Beanstalk environment wired into the VPC
- [ ] 3.4 Each module: validated variables, outputs, README, usage example

### Phase 4 — Azure Compute Modules

- [ ] 4.1 `modules/azure/compute-vm`: VM Scale Set + Load Balancer, managed identity
- [ ] 4.2 `modules/azure/kubernetes`: AKS cluster + node pools, Azure CNI, workload identity
- [ ] 4.3 `modules/azure/paas`: App Service plan + web app with VNet integration
- [ ] 4.4 Each module: validated variables, outputs, README, usage example

### Phase 5 — Data & Storage Modules

- [ ] 5.1 AWS `database`: RDS (PostgreSQL/MySQL) — multi-AZ, encryption at rest, credentials via Secrets Manager
- [ ] 5.2 AWS `storage`: S3 bucket — versioning, encryption, public access blocked
- [ ] 5.3 Azure `database`: Azure Database for PostgreSQL/MySQL flexible server
- [ ] 5.4 Azure `storage`: Storage account — private endpoints, encryption, soft delete
- [ ] 5.5 Outputs formatted for direct wiring into the compute modules

### Phase 6 — Monitoring, Security & Compliance Baseline

- [ ] 6.1 AWS `monitoring`: CloudWatch alarms/dashboards, CloudTrail, optional GuardDuty
- [ ] 6.2 Azure `monitoring`: Azure Monitor / Log Analytics, activity log, optional Defender
- [ ] 6.3 Encryption defaults (at rest and in transit) enforced across all modules
- [ ] 6.4 Least-privilege IAM/RBAC baseline roles
- [ ] 6.5 Tagging strategy (required tags: environment, region, project, owner)

### Phase 7 — Multi-Region & Failover Patterns

- [ ] 7.1 Shared region-variable design used consistently across all modules
- [ ] 7.2 AWS multi-region example (`af-south-1` primary + `eu-west-1` failover)
- [ ] 7.3 Azure multi-region example (South Africa North primary + West Europe failover)
- [ ] 7.4 Document latency from Lagos/Abuja to each region; DNS failover guidance (Route 53 / Traffic Manager)

### Phase 8 — Example Environments

- [ ] 8.1 `examples/aws/`: dev, staging, prod (VM-based stack)
- [ ] 8.2 `examples/aws/`: Kubernetes stack example
- [ ] 8.3 `examples/azure/`: dev, staging, prod (VM-based stack)
- [ ] 8.4 `examples/azure/`: Kubernetes and PaaS stack examples
- [ ] 8.5 Remote state backends (S3 + DynamoDB locking / Azure Blob + lease locking)

### Phase 9 — CI/CD Pipelines (GitHub Actions)

- [ ] 9.1 PR pipeline: `terraform fmt -check`, `validate`, `tflint` for every module
- [ ] 9.2 Security scanning: tfsec and Checkov on all modules
- [ ] 9.3 Plan-on-PR for examples using OIDC federation (no stored cloud secrets)
- [ ] 9.4 Release workflow: tag push → version bump → changelog entry

### Phase 10 — Testing & Quality Gates

- [ ] 10.1 Terratest suite for AWS network and compute modules
- [ ] 10.2 Terratest suite for Azure network and compute modules
- [ ] 10.3 CI runs tests on every PR; branch protection rules documented
- [ ] 10.4 Coverage report: which modules have tests, examples, and docs

### Phase 11 — Documentation, Release & Community

- [ ] 11.1 Full `README.md`: architecture diagrams, quick start per cloud
- [ ] 11.2 `docs/`: region selection guide for Nigerian workloads, cost notes, failover guide
- [ ] 11.3 `CHANGELOG.md` and semantic versioning policy
- [ ] 11.4 Go-public checklist: `SECURITY.md`, issue templates, license headers
- [ ] 11.5 Tag `v1.0.0`

## 5. Commit Policy

- One commit per completed phase; ticket work is squashed into its phase commit.
- Conventional Commits format: `feat|fix|docs|chore|test(<scope>): <summary>`.
- Clean history: no AI-attribution or co-author trailers, per project decision.
- Example: `feat(aws): add network module with multi-AZ subnets`

## 6. Progress Overview

| Phase | Status |
|---|---|
| 0 — Project Foundation | Not started |
| 1 — AWS Network Module | Not started |
| 2 — Azure Network Module | Not started |
| 3 — AWS Compute Modules | Not started |
| 4 — Azure Compute Modules | Not started |
| 5 — Data & Storage Modules | Not started |
| 6 — Monitoring & Security Baseline | Not started |
| 7 — Multi-Region & Failover | Not started |
| 8 — Example Environments | Not started |
| 9 — CI/CD Pipelines | Not started |
| 10 — Testing & Quality Gates | Not started |
| 11 — Documentation & Release | Not started |

Update this table and the ticket checkboxes as phases complete; each completed phase corresponds to one git commit.
