# Africa Terraform Config

Open source Terraform configuration templates for hosting applications in
Nigeria and across Africa on **AWS** and **Azure**.

Neither cloud operates a region in Nigeria today, so this project defaults to
the closest regions — AWS `af-south-1` (Cape Town) and Azure South Africa
North (Johannesburg) — while keeping every region configurable for multi-region
and failover designs.

> **Status: pre-release.** This repository is under active development.
> Follow progress in [PLAN.md](PLAN.md), which tracks development as phases
> subdivided into tickets.

## What's inside (planned)

| Path | Contents |
|---|---|
| `modules/aws/` | VPC network, EC2/ASG, EKS, Elastic Beanstalk, RDS, S3, CloudWatch modules |
| `modules/azure/` | VNet network, VMSS, AKS, App Service, Azure Database, Storage, Azure Monitor modules |
| `examples/` | Deployable dev / staging / prod stacks per cloud |
| `tests/` | Terratest suites |
| `docs/` | Region selection, cost, and failover guides |
| `.github/workflows/` | CI/CD pipelines (fmt, validate, lint, security scans, plan-on-PR) |

Each cloud offers three hosting models as separate modules: virtual machines,
Kubernetes, and PaaS.

## Quick start

Coming in Phase 8 (example environments). Until then, see
[PLAN.md](PLAN.md) for the development roadmap.

## Versions

- Terraform: see [`.terraform-version`](.terraform-version) and [`versions.tf`](versions.tf)
- AWS provider: `~> 6.75`
- AzureRM provider: `~> 5.16`
- TLS provider: `~> 4.0` (used by the AWS kubernetes module for IRSA)

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE)
