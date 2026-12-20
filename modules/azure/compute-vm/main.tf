locals {
  tags = merge(var.tags, { Region = var.location })

  # Derive the app NSG name from its ID to attach supplemental rules.
  # ID format: /subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Network/networkSecurityGroups/{name}
  app_nsg_name = element(split("/", var.app_nsg_id), 8)

  custom_data = base64encode(templatefile(
    var.custom_data_template_file != null ? var.custom_data_template_file : "${path.module}/templates/custom_data.sh.tftpl",
    merge(
      {
        name              = var.name
        app_port          = var.app_port
        health_probe_path = var.health_probe_path
      },
      var.custom_data_vars
    )
  ))
}

resource "azurerm_public_ip" "lb" {
  name                = "${var.name}-lb-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = local.tags
}

resource "azurerm_lb" "this" {
  name                = "${var.name}-lb"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "Standard"

  frontend_ip_configuration {
    name                 = "${var.name}-frontend"
    public_ip_address_id = azurerm_public_ip.lb.id
  }

  tags = local.tags
}

resource "azurerm_lb_backend_address_pool" "this" {
  name            = "${var.name}-pool"
  loadbalancer_id = azurerm_lb.this.id
}

resource "azurerm_lb_probe" "this" {
  name            = "${var.name}-probe"
  loadbalancer_id = azurerm_lb.this.id
  protocol        = "Http"
  port            = var.app_port
  request_path    = var.health_probe_path
}

resource "azurerm_lb_rule" "this" {
  name                           = "${var.name}-rule"
  loadbalancer_id                = azurerm_lb.this.id
  protocol                       = "Tcp"
  frontend_port                  = 80
  backend_port                   = var.app_port
  frontend_ip_configuration_name = azurerm_lb.this.frontend_ip_configuration[0].name
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.this.id]
  probe_id                       = azurerm_lb_probe.this.id

  # Outbound traffic from instances leaves via the subnet's NAT gateway
  # (network module), not via the load balancer's public IP.
  disable_outbound_snat = true
}

# Supplemental rules on the network module's app NSG. A Standard public load
# balancer preserves client source IPs, and health probes arrive from the
# AzureLoadBalancer service tag — neither matches the baseline ASG-only rule,
# so both are added here.
resource "azurerm_network_security_rule" "allow_lb_probe" {
  name                        = "allow-lb-probe"
  resource_group_name         = var.resource_group_name
  network_security_group_name = local.app_nsg_name
  priority                    = 120
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = tostring(var.app_port)
  source_address_prefix       = "AzureLoadBalancer"

  destination_application_security_group_ids = [var.app_asg_id]
}

resource "azurerm_network_security_rule" "allow_clients" {
  name                        = "allow-app-clients"
  resource_group_name         = var.resource_group_name
  network_security_group_name = local.app_nsg_name
  priority                    = 110
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = tostring(var.app_port)
  source_address_prefixes     = var.client_source_prefixes

  destination_application_security_group_ids = [var.app_asg_id]
}

resource "azurerm_linux_virtual_machine_scale_set" "this" {
  name                = "${var.name}-vmss"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = var.vm_sku
  instances           = var.instance_count
  admin_username      = var.admin_username
  upgrade_mode        = var.upgrade_mode
  zones               = var.zones == null ? null : [for z in var.zones : tostring(z)]
  custom_data         = local.custom_data
  health_probe_id     = azurerm_lb_probe.this.id

  disable_password_authentication = true

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.admin_ssh_key
  }

  source_image_reference {
    publisher = var.source_image_reference.publisher
    offer     = var.source_image_reference.offer
    sku       = var.source_image_reference.sku
    version   = var.source_image_reference.version
  }

  os_disk {
    storage_account_type = "Standard_LRS"
    caching              = "ReadWrite"
  }

  network_interface {
    name    = "${var.name}-nic"
    primary = true

    ip_configuration {
      name      = "${var.name}-ipconfig"
      primary   = true
      subnet_id = var.subnet_id

      application_security_group_ids         = [var.app_asg_id]
      load_balancer_backend_address_pool_ids = [azurerm_lb_backend_address_pool.this.id]
    }
  }

  identity {
    type = "SystemAssigned"
  }

  tags = local.tags
}
