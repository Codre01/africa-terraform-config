# AWS Multi-Region Example

Reference stack for active-passive failover across two AWS regions:
`af-south-1` (Cape Town, primary — nearest to Nigeria) and `eu-west-1`
(Ireland, failover), with optional Route 53 DNS failover in front.

## What it deploys

- Two complete regional stacks (network + compute-vm), each in its own region
  via aliased providers
- Optional Route 53 hosted zone with a health check on the primary ALB and
  PRIMARY/SECONDARY failover records pointing at `app.<domain_name>`

## Usage

```hcl
# terraform.tfvars
name          = "myapp-multiregion"
domain_name   = "example.com"   # omit to skip Route 53 entirely
instance_type = "t3.micro"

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

Without `domain_name`, the stack outputs both ALB DNS names and you can test
each region directly. With `domain_name`, delegate the domain to the output
`name_servers`, then `http://app.<domain_name>` serves the primary region and
fails over automatically when the Route 53 health check fails.

## How failover works

1. Route 53 health checkers probe `http://<primary-alb>/health` every 30
   seconds from multiple AWS regions.
2. After 3 consecutive failures, the PRIMARY record stops being answered and
   the SECONDARY record (failover region ALB) takes over.
3. Alias records to ALBs resolve with a fixed 60-second TTL, so clients see
   the switch within about a minute of detection.

## Important limitations

- **Cost**: this runs two full stacks continuously. The failover region is
  idle capacity you pay for — that is the price of a warm standby. Use
  `single_nat_gateway` (already set) and small instance types to minimize it.
- **Stateless tier only**: this example fails over the application tier. A
  production design also needs a data-tier strategy — RDS cross-region read
  replicas with promotion, or restoring from automated backups (longer RTO).
  See [docs/multi-region.md](../../../docs/multi-region.md).
- **State and sessions**: any session state must live outside the instances
  (ElastiCache, DynamoDB, or the database) for failover to be seamless.
- The health check path must return 200 from both regions; the default
  user-data template in compute-vm does.

## Requirements

| Name | Version |
|---|---|
| terraform | `~> 1.17.0` |
| aws provider | `~> 6.75` |
