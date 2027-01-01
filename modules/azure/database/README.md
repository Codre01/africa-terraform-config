# Azure Database Module (Flexible Server)

Managed relational database on Azure: an Azure Database for PostgreSQL or
MySQL flexible server, with optional private access via a delegated subnet
and private DNS zone from the [network module](../network). One module covers
both engines via the `engine` variable.

## Features

- PostgreSQL or MySQL flexible server (`engine` variable)
- Private access option: pass a delegated subnet + private DNS zone and public
  access is disabled automatically
- Public access option: disabled inbound by default; opt in per-IP/CIDR via
  `allowed_cidrs` firewall rules
- Optional zone-redundant or same-zone high availability
- Storage autogrow enabled; backups retained 7 days by default
- Burstable SKU defaults per engine, overridable via `sku_name`

## Usage

```hcl
provider "azurerm" {
  features {}
}

module "network" {
  source = "git::https://github.com/Codre01/africa-terraform-config.git//modules/azure/network"

  name     = "myapp-prod"
  location = "southafricanorth"

  private_dns_zones = ["privatelink.postgres.database.azure.com"]
}

module "database" {
  source = "git::https://github.com/Codre01/africa-terraform-config.git//modules/azure/database"

  name                = "myapp-prod-db"
  resource_group_name = module.network.resource_group_name
  location            = module.network.location

  engine                = "postgres"
  administrator_login   = "appadmin"
  administrator_password = var.db_admin_password # sensitive variable

  # Private access: delegate a subnet to Microsoft.DBforPostgreSQL/flexibleServers
  # (create it in your stack) and pass the network module's DNS zone.
  delegated_subnet_id = azurerm_subnet.db.id
  private_dns_zone_id = module.network.private_dns_zone_ids["privatelink.postgres.database.azure.com"]

  high_availability_mode = "ZoneRedundant"

  tags = {
    Environment = "prod"
    Project     = "myapp"
    Owner       = "team@example.com"
  }
}
```

For local development against this repository, use relative paths
(`source = "../../../../modules/azure/database"`).

## Public access instead

Omit `delegated_subnet_id` and the server is publicly reachable, but only
from the IPs/CIDRs in `allowed_cidrs` (empty by default = no inbound):

```hcl
module "database" {
  # ...
  allowed_cidrs = ["102.130.0.0/16"] # e.g. your office range
}
```

## Wiring into compute modules

Pass `module.database.fqdn` to applications as the database host (port 5432
for postgres, 3306 for mysql). With private access, only VNet-integrated
workloads resolve the FQDN — App Service needs the paas module's VNet
integration, AKS/VMSS workloads sit in the VNet already. Store
`administrator_password` in a secret store and inject it at deploy time; it
is a sensitive variable and never appears in logs.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | required | Server name (lowercase, 3-63 chars) |
| `resource_group_name` | `string` | required | From network module `resource_group_name` |
| `location` | `string` | required | From network module `location` |
| `engine` | `string` | `"postgres"` | `postgres` or `mysql` |
| `administrator_login` | `string` | `"appadmin"` | Admin username |
| `administrator_password` | `string` (sensitive) | required | Admin password |
| `sku_name` | `string` | `null` | Null = burstable default per engine |
| `storage_gb` | `number` | `32` | Storage size (min 20) |
| `engine_version` | `string` | `null` | Null = Azure default version |
| `backup_retention_days` | `number` | `7` | Backup retention, 1-35 days |
| `high_availability_mode` | `string` | `"Disabled"` | `Disabled`, `SameZone`, or `ZoneRedundant` |
| `delegated_subnet_id` | `string` | `null` | Delegated subnet for private access |
| `private_dns_zone_id` | `string` | `null` | Private DNS zone for private access |
| `public_network_access_enabled` | `bool` | `true` | Public access when no delegated subnet |
| `allowed_cidrs` | `list(string)` | `[]` | Firewall entries (IPs or CIDRs) for public access |
| `tags` | `map(string)` | `{}` | Required: Environment, Project, Owner (Region auto-applied) |

## Outputs

| Name | Description |
|---|---|
| `server_id` / `server_name` | Server ID and name |
| `fqdn` | Server FQDN for application configuration |
| `engine` | Engine in use |
| `administrator_login` | Admin username |
| `private_access` | Whether the server is private-only |

## Requirements

| Name | Version |
|---|---|
| terraform | `~> 1.17.0` |
| azurerm provider | `~> 5.16` |
