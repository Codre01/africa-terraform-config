# Azure PaaS Module (App Service)

Platform-as-a-service application hosting on Azure: a Linux App Service plan
and web app with regional VNet integration, so the app can reach private
resources (databases, storage private endpoints) inside the network module's
VNet. Designed to wire directly into the outputs of the
[network module](../network).

## Features

- Linux App Service plan (default B1 — regional VNet integration requires
  Basic or higher) and Linux web app
- Regional VNet integration via a dedicated subnet delegated to
  `Microsoft.Web/serverFarms`, created by this module in the network module's
  VNet
- HTTPS only, system-assigned managed identity
- Configurable runtime stack (`linux_fx_version`) and app settings

## Usage

```hcl
provider "azurerm" {
  features {}
}

module "network" {
  source = "git::https://github.com/Codre01/africa-terraform-config.git//modules/azure/network"

  name     = "myapp-prod"
  location = "southafricanorth"

  private_dns_zones = ["privatelink.database.windows.net"]
}

module "paas" {
  source = "git::https://github.com/Codre01/africa-terraform-config.git//modules/azure/paas"

  name                = "myapp-prod" # must be globally unique in Azure
  resource_group_name = module.network.resource_group_name
  location            = module.network.location
  virtual_network_name = module.network.vnet_name

  # 10.0.30.0/24 is free with the network module's default layout
  # (public=10.0.0.0/24, private=10.0.10.0/24, database=10.0.20.0/24)
  integration_subnet_prefix = "10.0.30.0/24"

  sku_name         = "B1"
  linux_fx_version = "PYTHON|3.12"

  app_settings = {
    ENVIRONMENT = "prod"
  }

  tags = {
    Environment = "prod"
    Project     = "myapp"
    Owner       = "team@example.com"
  }
}
```

For local development against this repository, use relative paths
(`source = "../../../../modules/azure/paas"`).

## Notes

- **Global naming**: the web app name becomes `<name>.azurewebsites.net` and
  must be unique across all of Azure.
- **Inbound vs outbound**: VNet integration gives the app *outbound* access
  into the VNet. To make the app itself private (inbound via private
  endpoint), add a private endpoint in a later phase or terminates TLS at
  Azure Front Door / Application Gateway.
- **Deployment**: this module provisions infrastructure only; deploy code via
  ZIP deploy, GitHub Actions, or `az webapp deploy`.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | required | Web app name; globally unique (1-32 chars) |
| `resource_group_name` | `string` | required | From network module `resource_group_name` |
| `location` | `string` | required | From network module `location` |
| `virtual_network_name` | `string` | required | VNet name (network module `vnet_name`) |
| `integration_subnet_prefix` | `string` | `"10.0.30.0/24"` | CIDR for the delegated integration subnet |
| `sku_name` | `string` | `"B1"` | Plan SKU; Basic+ required for VNet integration |
| `linux_fx_version` | `string` | `"PYTHON\|3.12"` | Runtime stack |
| `app_settings` | `map(string)` | `{}` | App settings / environment variables |
| `always_on` | `bool` | `true` | Avoid cold starts (Basic+ required) |
| `tags` | `map(string)` | `{}` | Required: Environment, Project, Owner (Region auto-applied) |

## Outputs

| Name | Description |
|---|---|
| `app_name` / `app_id` | Web app name and ID |
| `default_hostname` | `<name>.azurewebsites.net` |
| `identity_principal_id` | Managed identity principal ID |
| `service_plan_id` | App Service plan ID |
| `integration_subnet_id` | Delegated integration subnet ID |

## Requirements

| Name | Version |
|---|---|
| terraform | `~> 1.17.0` |
| azurerm provider | `~> 5.16` |
