# Azure Storage Module (Storage Account)

Secure-by-default Azure Storage account for application data: TLS 1.2
minimum, HTTPS only, no public blob access, soft delete for blobs and
containers, and an optional private endpoint that disables public network
access entirely. Designed to wire into the [network module](../network)'s
VNet and private DNS zones.

## Features

- Encryption at rest by default (Microsoft-managed keys); TLS 1.2 minimum and
  HTTPS-only enforced
- `allow_nested_items_to_be_public = false` — no anonymous blob access
- Soft delete on blobs and containers (7 days by default, configurable)
- Optional blob private endpoint (`enable_private_endpoint = true`) with
  automatic public network access shutdown and optional private DNS zone
  registration
- Replication choice from LRS to RAGZRS (`replication_type`)

## Usage

```hcl
provider "azurerm" {
  features {}
}

module "network" {
  source = "git::https://github.com/Codre01/africa-terraform-config.git//modules/azure/network"

  name     = "myapp-prod"
  location = "southafricanorth"

  private_dns_zones = ["privatelink.blob.core.windows.net"]
}

module "storage" {
  source = "git::https://github.com/Codre01/africa-terraform-config.git//modules/azure/storage"

  name                = "myappproduploads" # 3-24 lowercase alphanumerics, globally unique
  resource_group_name = module.network.resource_group_name
  location            = module.network.location

  replication_type = "ZRS"

  enable_private_endpoint = true
  subnet_id               = module.network.private_subnet_id
  private_dns_zone_id     = module.network.private_dns_zone_ids["privatelink.blob.core.windows.net"]

  tags = {
    Environment = "prod"
    Project     = "myapp"
    Owner       = "team@example.com"
  }
}
```

For local development against this repository, use relative paths
(`source = "../../../../modules/azure/storage"`).

## Wiring into compute modules

Pass `module.storage.primary_blob_endpoint` and `module.storage.storage_account_name`
to applications as configuration. Grant data access with a role assignment
(e.g. Storage Blob Data Contributor) on `module.storage.storage_account_id`
to the compute workload's managed identity — the compute-vm, kubernetes, and
paas modules all output their identity principal IDs for exactly this. With
the private endpoint enabled, only VNet-integrated workloads can reach the
account.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | required | Account name (3-24 lowercase alphanumerics, globally unique) |
| `resource_group_name` | `string` | required | From network module `resource_group_name` |
| `location` | `string` | required | From network module `location` |
| `account_tier` | `string` | `"Standard"` | `Standard` or `Premium` |
| `replication_type` | `string` | `"LRS"` | `LRS`, `ZRS`, `GRS`, `RAGRS`, `GZRS`, `RAGZRS` |
| `soft_delete_retention_days` | `number` | `7` | Soft delete retention, 1-365 days |
| `enable_private_endpoint` | `bool` | `false` | Blob private endpoint + public access off |
| `subnet_id` | `string` | `null` | PE subnet; required when private endpoint enabled |
| `private_dns_zone_id` | `string` | `null` | `privatelink.blob.core.windows.net` zone ID |
| `tags` | `map(string)` | `{}` | Required: Environment, Project, Owner (Region auto-applied) |

## Outputs

| Name | Description |
|---|---|
| `storage_account_id` | Account ID (for role assignments) |
| `storage_account_name` | Account name |
| `primary_blob_endpoint` | Blob endpoint URL for app configuration |
| `private_endpoint_id` | Private endpoint ID (null when disabled) |

## Requirements

| Name | Version |
|---|---|
| terraform | `~> 1.17.0` |
| azurerm provider | `~> 5.16` |
