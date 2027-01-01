# Azure Kubernetes Module (AKS)

Managed Kubernetes on Azure: an AKS cluster with a system node pool in a
private subnet, Azure CNI networking, and workload identity enabled. Designed
to wire directly into the outputs of the [network module](../network).

## Features

- AKS cluster with a system node pool in the private subnet
- Azure CNI (default): pods receive VNet IPs from the node subnet — size the
  subnet for nodes + pods (the network module's /24 fits small clusters)
- Workload identity enabled (OIDC issuer + workload identity), so pods can
  authenticate as Entra IDs without stored secrets
- Outbound traffic uses an AKS-managed Standard load balancer
  (`outbound_type = "loadBalancer"`); the user-assigned NAT gateway wiring was
  removed from the AzureRM 5.x provider
- The node pool is managed explicitly: the required `node_provisioning_profile`
  block is set to `mode = "Manual"` / `default_node_pools = "None"` so AKS does
  not auto-provision competing pools
- Optional autoscaling on the node pool, optional zonal placement
- Optional monitoring addon when a Log Analytics workspace ID is provided
- `kubernetes_version` defaults to null: AKS picks its current default
  supported version, so the module does not go stale as versions churn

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

module "kubernetes" {
  source = "git::https://github.com/Codre01/africa-terraform-config.git//modules/azure/kubernetes"

  name                = "myapp-prod"
  resource_group_name = module.network.resource_group_name
  location            = module.network.location
  subnet_id           = module.network.private_subnet_id

  node_vm_size = "Standard_DS2_v2"
  node_count   = 2
  node_zones   = [1, 2, 3]

  tags = {
    Environment = "prod"
    Project     = "myapp"
    Owner       = "team@example.com"
  }
}
```

For local development against this repository, use relative paths
(`source = "../../../../modules/azure/kubernetes"`).

After applying, configure kubectl:

```bash
az aks get-credentials --resource-group <rg> --name myapp-prod
```

## Cost notes

- AKS itself is free (you pay for nodes and associated resources); the uptime
  SLA tier costs extra per cluster per hour.
- With Azure CNI, every pod consumes an IP from the node subnet. The network
  module's default /24 private subnet supports roughly 250 nodes+pods
  combined — plan a larger subnet for bigger clusters.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | required | Cluster name (1-32 chars) |
| `resource_group_name` | `string` | required | From network module `resource_group_name` |
| `location` | `string` | required | From network module `location` |
| `subnet_id` | `string` | required | Node subnet (network module `private_subnet_id`) |
| `kubernetes_version` | `string` | `null` | Null = AKS default supported version |
| `node_vm_size` | `string` | `"Standard_DS2_v2"` | Node VM size |
| `node_count` | `number` | `2` | Fixed node count (autoscaling off) |
| `enable_auto_scaling` | `bool` | `false` | Autoscaling on the node pool |
| `node_min_count` / `node_max_count` | `number` | `2` / `4` | Autoscaling bounds |
| `node_zones` | `list(number)` | `null` | AZs for the node pool |
| `network_plugin` | `string` | `"azure"` | `azure` (CNI) or `kubenet` |
| `network_policy` | `string` | `"azure"` | `azure` or `calico` |
| `log_analytics_workspace_id` | `string` | `null` | Enables the monitoring addon when set |
| `tags` | `map(string)` | `{}` | Required: Environment, Project, Owner (Region auto-applied) |

## Outputs

| Name | Description |
|---|---|
| `cluster_name` / `cluster_id` | Cluster name and ID |
| `host` | Kubernetes API server hostname |
| `kube_config_raw` | Raw kubectl config (sensitive) |
| `oidc_issuer_url` | OIDC issuer URL for workload identity federation |
| `node_resource_group` | RG AKS creates for node resources |
| `identity_principal_id` | Cluster managed identity principal ID |

## Requirements

| Name | Version |
|---|---|
| terraform | `~> 1.17.0` |
| azurerm provider | `~> 5.16` |
