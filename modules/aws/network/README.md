# AWS Network Module

VPC foundation for application hosting in African regions (default target:
`af-south-1`, Cape Town — the AWS region nearest Nigeria). Provides a multi-AZ
VPC with public, private (application), and isolated database subnets, an
internet gateway, configurable NAT gateways, a three-tier security group
baseline, and optional VPC endpoints.

The module does not configure the provider — the caller owns the `provider
"aws"` block and therefore the region. All regions are supported; nothing is
hardcoded.

## Features

- VPC with DNS hostnames and DNS support enabled
- Public, private, and database subnets spread across `az_count` availability
  zones (default 2, multi-AZ by default)
- Internet gateway with a public route table
- NAT gateways: one per AZ for high availability (default) or a single shared
  gateway for cost savings (`single_nat_gateway = true`)
- Database subnets with no internet route at all
- Three-tier security groups: web (80/443 from allowed CIDRs) -> app
  (`app_port` from web only) -> database (`db_port` from app only)
- Optional free S3 gateway endpoint (enabled by default)
- Optional SSM interface endpoints for Session Manager without public IPs
  (disabled by default; billed hourly per endpoint per AZ)

## Usage

```hcl
provider "aws" {
  region = "af-south-1" # Cape Town — nearest AWS region to Nigeria
}

module "network" {
  source = "git::https://github.com/Codre01/africa-terraform-config.git//modules/aws/network"

  name     = "myapp-prod"
  vpc_cidr = "10.0.0.0/16"
  az_count = 3 # af-south-1 has 3 AZs

  tags = {
    Environment = "prod"
    Project     = "myapp"
    Owner       = "team@example.com"
  }
}
```

For local development against this repository, use a relative path instead:

```hcl
module "network" {
  source = "../../../../modules/aws/network"
  # ...
}
```

## Subnet layout

Subnets are carved out of `vpc_cidr` with `cidrsubnet(..., 8, n)` — a /16 VPC
yields /24 subnets:

| Tier | Host numbers | Internet access |
|---|---|---|
| Public | 0-9 | Direct via internet gateway |
| Private (app) | 10-19 | Outbound only via NAT gateway |
| Database | 20-29 | None (isolated route table) |

## Cost notes

- Per-AZ NAT gateways (the default) are billed hourly per gateway plus data
  processing. Set `single_nat_gateway = true` for non-production environments
  to halve or third that cost, accepting a single point of failure.
- The S3 gateway endpoint is free. SSM interface endpoints are billed hourly
  per endpoint per AZ and are opt-in.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | required | Name prefix for all resources (1-32 chars) |
| `vpc_cidr` | `string` | `"10.0.0.0/16"` | VPC CIDR block |
| `az_count` | `number` | `2` | AZs to spread subnets across (1-6) |
| `single_nat_gateway` | `bool` | `false` | One shared NAT gateway instead of one per AZ |
| `enable_s3_gateway_endpoint` | `bool` | `true` | Free S3 gateway endpoint for private/database subnets |
| `enable_ssm_endpoints` | `bool` | `false` | SSM/SSM Messages/EC2 Messages interface endpoints |
| `web_ingress_cidrs` | `list(string)` | `["0.0.0.0/0"]` | CIDRs allowed to reach the web tier on 80/443 |
| `app_port` | `number` | `8080` | App tier port, allowed from the web tier only |
| `db_port` | `number` | `5432` | Database port, allowed from the app tier only |
| `tags` | `map(string)` | `{}` | Required: Environment, Project, Owner (Region auto-applied) |

## Outputs

| Name | Description |
|---|---|
| `vpc_id` | ID of the VPC |
| `vpc_cidr_block` | CIDR block of the VPC |
| `availability_zones` | AZs used by the subnets |
| `public_subnet_ids` | Public subnet IDs |
| `private_subnet_ids` | Private application subnet IDs |
| `database_subnet_ids` | Isolated database subnet IDs |
| `public_route_table_id` | Public route table ID |
| `private_route_table_ids` | Private route table IDs |
| `nat_gateway_ids` | NAT gateway IDs |
| `web_security_group_id` | Web tier security group ID |
| `app_security_group_id` | Application tier security group ID |
| `database_security_group_id` | Database tier security group ID |

## Requirements

| Name | Version |
|---|---|
| terraform | `~> 1.17.0` |
| aws provider | `~> 6.75` |
