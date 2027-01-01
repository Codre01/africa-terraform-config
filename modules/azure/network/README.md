# Azure Network Module

VNet foundation for application hosting in African regions (default target:
South Africa North, Johannesburg — the Azure region nearest Nigeria). Provides
a resource group, a regional VNet with public, private (application), and
isolated database subnets, a three-tier NSG baseline, a NAT gateway for
outbound access, and optional private DNS zones for PaaS private endpoints.

The module does not configure the provider — the caller owns the
`provider "azurerm"` block (which requires a `features {}` block). The region
is an explicit module input (`location`), defaulting to `southafricanorth`.

## Features

- Resource group and regional VNet
- Public, private, and database subnets. Azure VNets are regional, so every
  subnet automatically spans all availability zones — unlike AWS, there are no
  per-AZ subnets. Zonal VM placement is handled by the compute modules.
- Three-tier NSG baseline using application security groups (ASGs) for tier
  chaining, the Azure equivalent of AWS security group chaining:
  web (80/443 from allowed sources) -> app (`app_port` from the web ASG only)
  -> database (`db_port` from the app ASG only, plus deny-all outbound
  internet)
- Standard SKU NAT gateway with static public IP on the private subnet
  (zone-redundant, so a single gateway is already highly available)
- Database subnet route table that drops all internet-bound traffic
  (next hop `None`) — defense in depth on top of the NSG deny rule
- Optional private DNS zones linked to the VNet for PaaS private endpoints

## Usage

```hcl
provider "azurerm" {
  features {}
}

module "network" {
  source = "git::https://github.com/Codre01/africa-terraform-config.git//modules/azure/network"

  name     = "myapp-prod"
  location = "southafricanorth" # Johannesburg — nearest Azure region to Nigeria
  vnet_cidr = "10.0.0.0/16"

  private_dns_zones = [
    "privatelink.database.windows.net",
    "privatelink.blob.core.windows.net",
  ]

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
  source = "../../../../modules/azure/network"
  # ...
}
```

The caller's provider block may also set `resource_providers_to_register` to
limit which Azure resource providers get registered against the subscription.

## Subnet layout

Subnets are carved out of `vnet_cidr` with `cidrsubnet(..., 8, n)` — a /16
VNet yields /24 subnets:

| Tier | Host number | Internet access |
|---|---|---|
| Public | 0 | Inbound 80/443 per NSG; outbound via default system route |
| Private (app) | 10 | Outbound only via NAT gateway |
| Database | 20 | None — NSG deny + route table drop |

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | required | Name prefix for all resources (1-32 chars) |
| `location` | `string` | `"southafricanorth"` | Azure region for all resources |
| `vnet_cidr` | `string` | `"10.0.0.0/16"` | VNet address space |
| `web_ingress_cidrs` | `list(string)` | `["Internet"]` | CIDRs or service tags allowed to reach the web tier on 80/443 |
| `app_port` | `number` | `8080` | App tier port, allowed from the web ASG only |
| `db_port` | `number` | `5432` | Database port, allowed from the app ASG only |
| `enable_nat_gateway` | `bool` | `true` | NAT gateway with static public IP on the private subnet |
| `private_dns_zones` | `list(string)` | `[]` | Private DNS zones to create and link to the VNet |
| `tags` | `map(string)` | `{}` | Required: Environment, Project, Owner (Region auto-applied) |

## Outputs

| Name | Description |
|---|---|
| `resource_group_name` / `resource_group_id` | Resource group name and ID |
| `location` | Azure region of the resources |
| `vnet_id` / `vnet_name` | Virtual network ID and name |
| `public_subnet_id` | Public subnet ID |
| `private_subnet_id` | Private application subnet ID |
| `database_subnet_id` | Isolated database subnet ID |
| `web_nsg_id` / `app_nsg_id` / `database_nsg_id` | Tier NSG IDs |
| `web_asg_id` / `app_asg_id` / `database_asg_id` | Tier ASG IDs — attach NICs or scale sets here |
| `nat_gateway_id` / `nat_public_ip_id` | NAT gateway and public IP IDs (null when disabled) |
| `database_route_table_id` | Database subnet route table ID |
| `private_dns_zone_ids` | Map of private DNS zone name to zone ID |

## Requirements

| Name | Version |
|---|---|
| terraform | `~> 1.17.0` |
| azurerm provider | `~> 5.16` |
