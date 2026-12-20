locals {
  tags = merge(var.tags, { Region = var.location })
}

# API server authorized IP ranges are not modeled by this module; use a
# private cluster or front the API with a restricted load balancer for
# strict setups.
# tfsec:ignore:azure-container-limit-authorized-ips -- not modeled, see above.
resource "azurerm_kubernetes_cluster" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  dns_prefix          = var.name
  kubernetes_version  = var.kubernetes_version

  role_based_access_control_enabled = true

  default_node_pool {
    name                 = "system"
    vm_size              = var.node_vm_size
    vnet_subnet_id       = var.subnet_id
    zones                = var.node_zones == null ? null : [for z in var.node_zones : tostring(z)]
    auto_scaling_enabled = var.enable_auto_scaling
    node_count           = var.enable_auto_scaling ? null : var.node_count
    min_count            = var.enable_auto_scaling ? var.node_min_count : null
    max_count            = var.enable_auto_scaling ? var.node_max_count : null
  }

  # AzureRM 5.x requires this block. mode = "Manual" because this module
  # manages the node pool explicitly via default_node_pool above rather than
  # letting AKS auto-provision pools.
  node_provisioning_profile {
    mode               = "Manual"
    default_node_pools = "None"
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin    = var.network_plugin
    network_policy    = var.network_policy
    load_balancer_sku = "standard"
    outbound_type     = "loadBalancer"
  }

  # Workload identity: pods can authenticate as Azure AD identities without
  # storing secrets. Requires the OIDC issuer, enabled here together.
  oidc_issuer_enabled       = true
  workload_identity_enabled = true

  dynamic "oms_agent" {
    for_each = var.log_analytics_workspace_id == null ? [] : [1]

    content {
      log_analytics_workspace_id = var.log_analytics_workspace_id
    }
  }

  tags = local.tags
}
