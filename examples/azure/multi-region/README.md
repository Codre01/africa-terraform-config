# Azure Multi-Region Example

Reference stack for active-passive failover across two Azure regions:
South Africa North (Johannesburg, primary — nearest to Nigeria) and West
Europe (Amsterdam, failover), with optional Traffic Manager DNS failover.

## What it deploys

- Two complete regional stacks (network + compute-vm) in one subscription,
  distinguished by name prefix and `location` — the AzureRM provider is not
  region-bound, so no provider aliases are needed (unlike the AWS example)
- Optional Traffic Manager profile with priority routing: primary endpoint
  (priority 1) and failover endpoint (priority 2), monitored over HTTP

## Usage

```hcl
# terraform.tfvars
name             = "myapp-multiregion"
admin_ssh_key    = "ssh-ed25519 AAAA..." # your public key
# Omit to skip Traffic Manager entirely:
traffic_manager_relative_name = "myapp-multiregion-tm" # must be globally unique

tags = {
  Environment = "dev"
  Project     = "myapp"
  Owner       = "team@example.com"
}
```

```bash
terraform init
terraform plan
terraform apply
```

Without `traffic_manager_relative_name`, the stack outputs both load balancer
IPs. With it, `http://<label>.trafficmanager.net` serves the primary region
and fails over when the monitor fails; point a custom domain at the profile
with a CNAME to the output `traffic_manager_fqdn`.

## How failover works

1. Traffic Manager probes `http://<endpoint-ip>:80/health` every 30 seconds
   (the load balancer frontend port, which forwards to the app port).
2. After 3 tolerated failures, the primary endpoint is marked degraded and
   DNS answers with the failover endpoint (priority 2).
3. The profile DNS TTL is 60 seconds, so clients see the switch within about
   a minute of detection. Note that some resolvers cache longer.

## Important limitations

- **Cost**: two full stacks run continuously — the failover region is idle
  capacity you pay for (warm standby).
- **Stateless tier only**: data-tier failover (geo-redundant storage, database
  geo-restore or failover groups) is a separate design decision. See
  [docs/multi-region.md](../../../docs/multi-region.md).
- The NSG rules in both stacks allow the `AzureTrafficManager` service tag in
  addition to `Internet`, because monitor probes arrive from Azure
  infrastructure addresses.
- The health probe path must return 200 from both regions; the default
  cloud-init template in compute-vm does.

## Requirements

| Name | Version |
|---|---|
| terraform | `~> 1.17.0` |
| azurerm provider | `~> 5.16` |
