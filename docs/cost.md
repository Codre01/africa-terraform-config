# Cost Notes

What drives cost in these modules, how the example environments are sized,
and how to keep spending down. Prices change frequently — treat the figures
below as relative guidance, and check the cloud pricing pages for current
numbers in your chosen region.

## Cost drivers by module

### Network (both clouds)

- **NAT gateway** is usually the surprise line item: charged **per hour per
  gateway** plus **per GB processed**. The AWS network module defaults to a
  single shared NAT gateway (`single_nat_gateway = true`); per-AZ NAT
  multiplies the hourly cost by the AZ count but removes a single point of
  failure. The Azure network module deploys one NAT gateway by default
  (`enable_nat_gateway`).
- Public IPv4 addresses (AWS now charges for these; Azure charges for
  Standard public IPs).
- VPC/VNet itself, subnets, route tables, NSGs/security groups: **free**.
- VPC endpoints (AWS, optional): interface endpoints charge hourly + per GB;
  the S3 gateway endpoint is free.

### Compute

- **AWS compute-vm**: EC2 instances (per hour, per type) + ALB (per hour +
  per LCU) + EBS volumes. `t3.micro`/`t3.small` dev sizing keeps this minimal.
- **Azure compute-vm**: VMSS instances + Standard load balancer (per hour +
  per GB) + public IP + managed disks.
- **Kubernetes**: EKS charges **per cluster per hour** (~$0.10/h) on top of
  worker nodes; AKS has a free tier but charges for the Standard tier and
  per-node. Clusters are the classic "forgot to destroy dev" cost — destroy
  dev clusters when idle.
- **PaaS**: Elastic Beanstalk itself is free (you pay for the underlying
  resources); App Service plans charge per hour per SKU (B1 is the cheapest
  tier that supports VNet integration).

### Data & storage

- **RDS / flexible server**: instance hours (multi-AZ roughly doubles it) +
  storage GB-month + backup storage beyond the free allowance + I/O. The
  examples default to burstable classes (`db.t3.micro`, `B_Standard_B1ms`)
  for dev.
- **S3 / Storage accounts**: per GB-month + requests + egress. Versioning
  and soft delete retain old data — set lifecycle rules (the state-bootstrap
  examples expire old versions after 90 / 30 days).
- **Secrets Manager / Key Vault**: small per-secret monthly charges.

### Monitoring & security

- **CloudWatch**: logs ingestion + storage, alarms (first 10 free-ish
  tier), dashboards (first 3 free). CloudTrail: first trail free, S3 storage
  costs apply; GuardDuty charges per GB analyzed.
- **Log Analytics**: per GB ingested + retention beyond 30 days. Defender
  for Cloud plans charge per resource type (servers, databases, storage).
- Keep `retention_in_days` at 30 for dev; raise only where compliance
  requires it.

## How the examples are sized

| Environment | Posture | Key settings |
|---|---|---|
| `dev` | Minimal | 1 instance / 1 node, single NAT, burstable DB, no multi-AZ, no deletion protection, auditing off |
| `staging` | Production-like | 2 instances, zonal placement, SameZone DB HA, GuardDuty/Defender optional |
| `prod` | Full | 3+ instances across AZs, per-AZ NAT, multi-AZ / ZoneRedundant DB, deletion protection, CloudTrail/Defender on |

## Optimization checklist

1. **Destroy dev/staging when idle** — especially Kubernetes clusters and
   NAT gateways, which bill hourly whether used or not.
2. **Single NAT gateway** outside production (`single_nat_gateway = true`).
3. **Burstable instance classes** for non-production databases.
4. **Skip final snapshots** in dev (`db_skip_final_snapshot = true`) and keep
   deletion protection off outside prod.
5. **Log retention**: 30 days default; archive to cheaper storage if you
   need longer.
6. **S3 lifecycle rules** for versioned buckets (the state-bootstrap examples
   include them).
7. **Tag everything** (`Environment`, `Project`, `Owner` are enforced) so
   cost allocation reports can attribute spend — see
   [docs/tagging-strategy.md](tagging-strategy.md).
8. **Use the cloud cost calculators** before applying prod tfvars; the
   examples are templates, not estimates.
