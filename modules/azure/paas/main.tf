locals {
  tags = merge(var.tags, { Region = var.location })
}

resource "azurerm_service_plan" "this" {
  name                = "${var.name}-plan"
  location            = var.location
  resource_group_name = var.resource_group_name
  os_type             = "Linux"
  sku_name            = var.sku_name

  tags = local.tags
}

# Dedicated subnet for regional VNet integration, delegated to App Service.
# Created here (rather than reused from the network module) because the
# delegation requirement is specific to App Service.
resource "azurerm_subnet" "integration" {
  name                 = "${var.name}-app-integration"
  resource_group_name  = var.resource_group_name
  virtual_network_name = var.virtual_network_name
  address_prefixes     = [var.integration_subnet_prefix]

  delegation {
    name = "Microsoft.Web/serverFarms"

    service_delegation {
      name = "Microsoft.Web/serverFarms"
    }
  }
}

resource "azurerm_linux_web_app" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  service_plan_id     = azurerm_service_plan.this.id

  https_only = true

  site_config {
    always_on        = var.always_on
    linux_fx_version = var.linux_fx_version
  }

  app_settings = var.app_settings

  # Regional VNet integration: outbound calls from the app resolve and route
  # into the VNet (e.g. to private endpoints in the database subnet).
  virtual_network_subnet_id = azurerm_subnet.integration.id

  identity {
    type = "SystemAssigned"
  }

  tags = local.tags
}
