# Multi-Region Design, Latency & Failover Guide

Covers the region conventions used across all modules (ticket 7.1), measured
latency from Nigerian population centers (7.4), and DNS failover guidance for
both clouds.

## 1. Region conventions across modules (7.1)

All modules treat region as an input, never a hardcoded value. The conventions
differ per cloud because the providers differ:

| Cloud | How region is chosen | Multi-region pattern |
|---|---|---|
| AWS | The **caller's provider block** owns the region; modules are region-agnostic and never configure a provider | One aliased provider per region; pass `providers = { aws = aws.<alias> }` to each module instance ([example](../examples/aws/multi-region)) |
| Azure | Every module takes a **`location` input** (the AzureRM provider is not region-bound) | One provider serves all regions; instantiate modules with different `location` values and distinct name prefixes so resource groups do not collide ([example](../examples/azure/multi-region)) |

Audit result (Phase 7): no AWS module contains a region literal. Azure modules
take `location` as a required input, except `azure/network`, which defaults to
`southafricanorth` — the documented "nearest Nigeria" default from the project
decisions, overridable like any input. All other Azure modules require
`location` explicitly (typically passed from the network module's output).

Defaults nearest Nigeria, per the project region strategy:

| Cloud | Primary | Failover options |
|---|---|---|
| AWS | `af-south-1` (Cape Town) | `eu-west-1` (Ireland) |
| Azure | South Africa North (Johannesburg) | South Africa West (Cape Town), West Europe (Amsterdam), North Europe (Dublin) |

## 2. Latency from Nigeria (7.4)

Approximate round-trip times to candidate regions. **These are indicative
figures compiled from public measurements (2026), not guarantees** — routing
varies by ISP, time of day, and path. Measure from your own users before
committing (tools: Route 53 health check latency graphs, Azure Network
Watcher, cloudping-style probes from Lagos ISPs).

| Destination | Lagos | Abuja / Kano | Notes |
|---|---|---|---|
| AWS `af-south-1` (Cape Town) | **~56 ms** (cloud probe) | ~70-100 ms (est.) | Best measured cloud latency from Lagos; consumer pings to Cape Town run 160-240 ms due to residential routing via Europe |
| Azure South Africa North (Johannesburg) | **~73 ms** (cloud probe) | ~90-120 ms (est.) | Johannesburg probes measured 73 ms from Lagos |
| Azure South Africa West (Cape Town) | ~56-80 ms (est.) | ~70-100 ms (est.) | Same metro as af-south-1; fewer services than South Africa North |
| AWS `eu-west-1` (Dublin) | ~115-150 ms | ~130-170 ms (est.) | Lagos-Europe probes measure ~115 ms (West African cables land in France/Portugal, then terrestrial to Dublin) |
| Azure West Europe (Amsterdam) | ~115 ms | ~130-170 ms (est.) | Lagos-Amsterdam measured 114.9 ms |
| Azure North Europe (Dublin) | ~115-150 ms | ~130-170 ms (est.) | Same metro as eu-west-1 |

Key takeaways for Nigerian workloads:

- **South African regions are 2-3x closer than European regions** for Lagos
  users (~56-73 ms vs ~115 ms). For latency-sensitive apps (payments, real-time
  collaboration), primary in South Africa is the right default.
- **Abuja and Kano** add roughly 15-40 ms over Lagos figures (estimates — no
  public cloud probes found; measure with your own user base).
- **Consumer vs cloud paths differ wildly**: residential pings to Cape Town
  measured 160-240 ms while cloud probes measured 56 ms, because home ISPs
  route via Europe. Always measure from real user connections, not data-center
  probes.

## 3. DNS failover guidance (7.4)

Both example stacks implement active-passive DNS failover. The patterns:

### AWS — Route 53 failover routing policy

- Health check probes the primary ALB's `/health` every 30 s from multiple AWS
  regions (`failure_threshold = 3`).
- `failover_routing_policy { type = "PRIMARY" }` record with `health_check_id`;
  a `SECONDARY` record points at the failover ALB.
- Alias records to ALBs resolve with a fixed 60 s TTL — expect failover
  visible to clients within ~1-2 minutes of the primary failing.
- Requires a public hosted zone for a domain you own; delegate to the zone's
  name servers.

### Azure — Traffic Manager priority routing

- `traffic_routing_method = "Priority"` with endpoints at priority 1
  (primary) and 2 (failover); monitor probes `http://<ip>:80/health` every 30 s
  with 3 tolerated failures.
- Profile DNS TTL 60 s; point a custom domain at `<label>.trafficmanager.net`
  with a CNAME.
- NSG rules must allow the `AzureTrafficManager` service tag — monitor probes
  come from Azure infrastructure addresses that the `Internet` tag does not
  cover (the example sets this).

### Design checklist for production failover

1. **Health checks must test the real user path** — probe through the load
   balancer on the app port, not just a ping of the instance.
2. **TTL is your RTO floor**: with 60 s TTLs plus detection time, plan for
   1-3 minutes of failover time; lower TTLs increase DNS query load.
3. **Stateless app tier only**: sessions, uploads, and caches must live
   outside the compute tier (managed cache, object storage, database) or
   users lose state on failover.
4. **Data tier is the hard part**: the examples fail over compute only.
   Production designs need RDS cross-region read replicas with promotion
   (AWS) or failover groups / geo-restore (Azure SQL / PostgreSQL flexible
   server), plus replicated object storage (S3 CRR / Azure GRS+ZRS). These
   carry their own RPO (data loss window) — typically minutes to hours for
   backup-restore, seconds for synchronous replication at high cost.
5. **Warm standby costs double**: both examples run two full stacks. For
   cost-sensitive workloads consider pilot-light (minimal failover capacity
   scaled up on detection) instead.
6. **Test failover regularly**: stop the primary stack in a game day and
   verify DNS switch, data consistency, and monitoring alerts.

## Related

- [AWS multi-region example](../examples/aws/multi-region)
- [Azure multi-region example](../examples/azure/multi-region)
- [Tagging strategy](tagging-strategy.md) — the `Region` tag is auto-applied
  per stack, so multi-region resources are distinguishable in cost reports
