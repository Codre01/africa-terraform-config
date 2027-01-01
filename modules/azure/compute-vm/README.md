# Azure Compute VM Module

Production-style virtual machine hosting on Azure: an internet-facing
Standard load balancer in front of a Linux virtual machine scale set running
in a private subnet. Designed to wire directly into the outputs of the
[network module](../network).

## Features

- Standard SKU public load balancer with HTTP probe and a port-80 rule
- Linux VM scale set in the private subnet, attached to the app tier ASG and
  the load balancer backend pool
- System-assigned managed identity on the scale set
- SSH-key-only authentication (password auth disabled); Ubuntu 24.04 LTS
  image by default, overridable via `source_image_reference`
- Cloud-init templating: a default template starts a minimal HTTP server that
  passes the load balancer probe out of the box; bring your own template file
  and variables for real applications
- Optional zonal placement (`zones = [1, 2, 3]`) for availability zone spread
- Outbound traffic leaves via the network module's NAT gateway
  (`disable_outbound_snat = true` on the LB rule)

## Usage

```hcl
provider "azurerm" {
  features {}
}

module "network" {
  source = "git::https://github.com/Codre01/africa-terraform-config.git//modules/azure/network"

  name     = "myapp-prod"
  location = "southafricanorth"
}

module "compute" {
  source = "git::https://github.com/Codre01/africa-terraform-config.git//modules/azure/compute-vm"

  name                = "myapp-prod"
  resource_group_name = module.network.resource_group_name
  location            = module.network.location
  subnet_id           = module.network.private_subnet_id
  app_nsg_id          = module.network.app_nsg_id
  app_asg_id          = module.network.app_asg_id

  admin_ssh_key     = var.admin_ssh_key # public key, sensitive variable
  app_port          = 8080              # must match the network module
  health_probe_path = "/health"
  vm_sku            = "Standard_B2s"
  instance_count    = 2
  zones             = [1, 2, 3]         # southafricanorth has 3 zones

  tags = {
    Environment = "prod"
    Project     = "myapp"
    Owner       = "team@example.com"
  }
}

output "url" {
  value = "http://${module.compute.lb_public_ip_address}"
}
```

For local development against this repository, use relative paths
(`source = "../../../../modules/azure/compute-vm"`).

## NSG rules this module adds

A Standard public load balancer **preserves client source IPs**, and health
probes arrive from the `AzureLoadBalancer` service tag — neither matches the
network module's baseline ASG-only app rule. This module therefore appends two
rules to the app NSG (passed in as `app_nsg_id`):

| Rule | Priority | Source | Destination |
|---|---|---|---|
| `allow-app-clients` | 110 | `var.client_source_prefixes` (default `Internet`) | `app_port` on the app ASG |
| `allow-lb-probe` | 120 | `AzureLoadBalancer` service tag | `app_port` on the app ASG |

## Custom cloud-init

Pass `custom_data_template_file` (rendered with `templatefile()`, then
base64-encoded) and `custom_data_vars`. The template always receives `name`,
`app_port`, and `health_probe_path`.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | required | Name prefix (1-32 chars) |
| `resource_group_name` | `string` | required | From network module `resource_group_name` |
| `location` | `string` | required | From network module `location` |
| `subnet_id` | `string` | required | Instance subnet (network module `private_subnet_id`) |
| `app_nsg_id` | `string` | required | App NSG to append rules to (network module `app_nsg_id`) |
| `app_asg_id` | `string` | required | App ASG for NICs (network module `app_asg_id`) |
| `vm_sku` | `string` | `"Standard_B2s"` | VM size |
| `instance_count` | `number` | `2` | Scale set instance count |
| `zones` | `list(number)` | `null` | AZs to spread across, e.g. `[1, 2, 3]` |
| `admin_username` | `string` | `"azureuser"` | Admin username |
| `admin_ssh_key` | `string` (sensitive) | required | Public SSH key; password auth disabled |
| `app_port` | `number` | `8080` | App port; must match the network module |
| `health_probe_path` | `string` | `"/health"` | LB probe path |
| `client_source_prefixes` | `list(string)` | `["Internet"]` | Sources allowed through the LB to `app_port` |
| `source_image_reference` | `object` | Ubuntu 24.04 LTS | Marketplace image |
| `custom_data_template_file` | `string` | `null` | Custom cloud-init template path |
| `custom_data_vars` | `map(string)` | `{}` | Extra template variables |
| `upgrade_mode` | `string` | `"Manual"` | `Manual`, `Automatic`, or `Rolling` |
| `tags` | `map(string)` | `{}` | Required: Environment, Project, Owner (Region auto-applied) |

## Outputs

| Name | Description |
|---|---|
| `lb_public_ip_address` | Load balancer public IP — point users or DNS here |
| `lb_id` / `public_ip_id` | Load balancer and public IP IDs |
| `vmss_id` / `vmss_name` | Scale set ID and name |
| `vmss_identity_principal_id` | Managed identity principal ID |

## Requirements

| Name | Version |
|---|---|
| terraform | `~> 1.17.0` |
| azurerm provider | `~> 5.16` |
