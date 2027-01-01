# Azure Monitoring Module

Subscription-level monitoring baseline for Azure stacks: a Log Analytics
workspace, Activity Log streaming via diagnostic setting, and optional
Microsoft Defender for Cloud plans with a security contact. The workspace
output wires directly into the kubernetes module's `log_analytics_workspace_id`
input.

## Features

- **Log Analytics workspace** (PerGB2018, 30-day retention default)
- **Activity Log diagnostic setting** (default on): streams subscription
  control-plane events (Administrative, Security, ServiceHealth, Alert,
  Recommendation, Policy, Autoscale, ResourceHealth) into the workspace
- **Microsoft Defender for Cloud** (opt-in): per-plan pricing on the
  subscription (VirtualMachines, Storage, KubernetesService, KeyVaults by
  default)
- **Security contact** (opt-in): email notifications for Defender alerts

## Usage

```hcl
provider "azurerm" {
  features {}
}

module "monitoring" {
  source = "git::https://github.com/Codre01/africa-terraform-config.git//modules/azure/monitoring"

  name                = "myapp-prod"
  resource_group_name = module.network.resource_group_name
  location            = module.network.location

  enable_defender       = true
  security_contact_email = "ops@example.com"

  tags = {
    Environment = "prod"
    Project     = "myapp"
    Owner       = "team@example.com"
  }
}

# Wire the workspace into AKS monitoring:
module "kubernetes" {
  source = "git::https://github.com/Codre01/africa-terraform-config.git//modules/azure/kubernetes"

  # ...
  log_analytics_workspace_id = module.monitoring.workspace_resource_id
}
```

For local development against this repository, use relative paths
(`source = "../../../../modules/azure/monitoring"`).

## Notes

- The Activity Log diagnostic setting is subscription-scoped: deploy this
  module once per subscription, not once per region or workload.
- Defender plans are billed per resource type per month; review the plan list
  for ephemeral environments.
- Resource-level logs (NSG flow logs, Key Vault, storage) are not covered here
  — add diagnostic settings per resource in your stack, pointing at
  `module.monitoring.workspace_resource_id`.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | required | Name prefix (1-32 chars) |
| `resource_group_name` | `string` | required | From network module `resource_group_name` |
| `location` | `string` | required | From network module `location` |
| `retention_in_days` | `number` | `30` | Workspace retention, 30-730 days |
| `enable_activity_log` | `bool` | `true` | Activity Log diagnostic setting |
| `activity_log_categories` | `list(string)` | 8 categories | Categories to stream |
| `enable_defender` | `bool` | `false` | Defender for Cloud plans |
| `defender_plans` | `list(string)` | 4 plans | Plans to enable |
| `defender_tier` | `string` | `"Standard"` | Pricing tier |
| `security_contact_email` | `string` | `null` | Defender alert email |
| `tags` | `map(string)` | `{}` | Required: Environment, Project, Owner (Region auto-applied) |

## Outputs

| Name | Description |
|---|---|
| `workspace_id` | Workspace GUID (agents, AKS addon) |
| `workspace_resource_id` | Workspace resource ID (diagnostic settings, AKS module input) |
| `workspace_name` | Workspace name |
| `primary_shared_key` | Workspace key (sensitive) |
| `activity_log_setting_id` | Diagnostic setting ID (null when disabled) |
| `defender_enabled` | Whether Defender plans are on |

## Requirements

| Name | Version |
|---|---|
| terraform | `~> 1.17.0` |
| azurerm provider | `~> 5.16` |
