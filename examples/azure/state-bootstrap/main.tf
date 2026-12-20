locals {
  tags = merge(var.tags, { Region = var.location })
}

resource "azurerm_resource_group" "state" {
  name     = var.resource_group_name
  location = var.location

  tags = local.tags
}

# Storage account holding Terraform state blobs.
# Kept as raw resources (not the storage module) so the account name is
# exact: backend.hcl files must reference the precise name.
resource "azurerm_storage_account" "state" {
  name                = var.storage_account_name
  location            = azurerm_resource_group.state.location
  resource_group_name = azurerm_resource_group.state.name

  account_tier             = "Standard"
  account_replication_type = "LRS"

  min_tls_version            = "TLS1_2"
  https_traffic_only_enabled = true

  # Public access stays on so `terraform init` works from CI runners and
  # laptops; access is controlled by RBAC + the account key, and the
  # container itself is private. Restrict with firewall rules or a private
  # endpoint if your policy requires it.
  public_network_access = "Enabled"

  blob_properties {
    versioning_enabled = true

    delete_retention_policy {
      days = 30
    }
  }

  tags = local.tags
}

resource "azurerm_storage_container" "state" {
  name                  = var.container_name
  storage_account_id    = azurerm_storage_account.state.id
  container_access_type = "private"
}
