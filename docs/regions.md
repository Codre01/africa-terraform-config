# Region Selection Guide for Nigerian Workloads

Neither AWS nor Azure operates a region in Nigeria today. This guide helps you
choose regions for workloads serving users in Nigeria (Lagos, Abuja, Kano) and
the wider African market. All regions in this project are module inputs —
never hardcoded — so any choice below is a variable override, not a code
change.

## The candidates

| Cloud | Region | Location | Role in this project |
|---|---|---|---|
| AWS | `af-south-1` | Cape Town, South Africa | **Default primary** — nearest AWS region to Nigeria |
| AWS | `eu-west-1` | Dublin, Ireland | Default failover/secondary |
| Azure | South Africa North | Johannesburg, South Africa | **Default primary** — nearest Azure region to Nigeria |
| Azure | South Africa West | Cape Town, South Africa | Secondary option (fewer services) |
| Azure | West Europe | Amsterdam, Netherlands | Default failover/secondary |

## Latency from Nigeria (summary)

Approximate round-trip times; the full measured table with caveats lives in
[docs/multi-region.md](docs/multi-region.md#2-latency-from-nigeria-74).

| Destination | Lagos | Abuja / Kano |
|---|---|---|
| AWS `af-south-1` (Cape Town) | ~56 ms (cloud probe) | ~70-100 ms (est.) |
| Azure South Africa North (Johannesburg) | ~73 ms (cloud probe) | ~90-120 ms (est.) |
| Azure South Africa West (Cape Town) | ~56-80 ms (est.) | ~70-100 ms (est.) |
| AWS `eu-west-1` / Azure West Europe | ~115-150 ms | ~130-170 ms (est.) |

Key takeaways:

- **South African regions are 2-3x closer than European regions** for Lagos
  users. For latency-sensitive workloads (payments, real-time collaboration),
  primary in South Africa is the right default — and it is what this project
  ships.
- **Consumer vs cloud paths differ wildly**: residential pings to Cape Town
  measured 160-240 ms while cloud probes measured 56 ms, because home ISPs
  route via Europe. Always measure from real user connections.
- Abuja and Kano add roughly 15-40 ms over Lagos figures (estimates).

## Decision framework

1. **Latency requirement.** Under ~100 ms RTT for interactive apps → South
   Africa primary. Batch/analytics workloads can tolerate Europe.
2. **Service availability.** Not every service is in every region. South
   Africa North (Azure) has broader service coverage than South Africa West;
   `af-south-1` (AWS) is more limited than `eu-west-1` — check the service
   you need (e.g. specific EKS/AKS versions, RDS engine versions, GuardDuty)
   before committing. This is the most common reason to choose Europe as
   primary despite the latency cost.
3. **Compliance and data residency.** Nigerian data protection law (NDPA
   2023) and sector rules (CBN for financial services, NITDA guidelines) may
   constrain where personal data is stored and processed. South African
   regions keep data on the African continent; European regions may be
   required or preferred by enterprise customers with EU data-residency
   contracts. Confirm with your compliance team — this project does not make
   that determination for you.
4. **Cost.** Pricing varies per region; South African regions are typically
   priced at or near European levels for core services, but verify current
   pricing for your specific services. See [docs/cost.md](cost.md).
5. **Failover pairing.** Pick a primary/secondary pair with similar service
   catalogs: `af-south-1` + `eu-west-1` (AWS) or South Africa North +
   West Europe (Azure) are the pairs implemented in
   [examples/aws/multi-region](../examples/aws/multi-region) and
   [examples/azure/multi-region](../examples/azure/multi-region). See the
   [failover guide](multi-region.md#3-dns-failover-guidance-74) for DNS
   failover patterns.

## Recommendations by workload

| Workload | Primary | Secondary | Rationale |
|---|---|---|---|
| Consumer web/mobile app, Lagos users | `af-south-1` / South Africa North | `eu-west-1` / West Europe | Lowest latency, continent-resident data |
| Payments / fintech (CBN-regulated) | South Africa region | Second African region or Europe per compliance sign-off | Latency + regulatory review required |
| Internal tools, low latency sensitivity | Any | Any | Optimize for service availability and cost |
| Disaster-recovery-only footprint | Europe | — | Cheapest warm-standby; accept higher latency in failover |
| Multi-continent SaaS | South Africa + Europe active-active | — | See multi-region example; requires data replication design |

## How to override the region

Every module and example takes the region as an input:

```hcl
# AWS — provider region (examples set this from var.region)
provider "aws" {
  region = "eu-west-1"
}

# Azure — location variable
module "network" {
  source   = "./modules/azure/network"
  location = "westeurope"
  # ...
}
```

In the example stacks, override per environment in `environments/*.tfvars`
(`region = "..."` for AWS, `location = "..."` for Azure).

## Measure before you commit

- AWS: Route 53 health check latency graphs, or run probes from Lagos ISPs.
- Azure: Azure Network Watcher connection monitors, or third-party probes.
- Always measure from real user connections (residential ISPs route
  differently than cloud probes).
