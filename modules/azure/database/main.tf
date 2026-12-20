locals {
  is_postgres    = var.engine == "postgres"
  private_access = var.delegated_subnet_id != null

  sku_name = var.sku_name != null ? var.sku_name : (
    local.is_postgres ? "B_Standard_B1ms" : "B_Standard_B1s"
  )

  tags = merge(var.tags, { Region = var.location })

  # The two engine resources have different schemas; try() picks whichever
  # one exists for outputs and firewall wiring.
  server_id   = try(azurerm_postgresql_flexible_server.this[0].id, azurerm_mysql_flexible_server.this[0].id)
  server_name = try(azurerm_postgresql_flexible_server.this[0].name, azurerm_mysql_flexible_server.this[0].name)
  server_fqdn = try(azurerm_postgresql_flexible_server.this[0].fqdn, azurerm_mysql_flexible_server.this[0].fqdn)

  # Firewall rules only matter for public access; keyed by index for stable names.
  firewall_rules = local.private_access ? {} : { for i, c in var.allowed_cidrs : "allow-${i}" => c }
}

resource "azurerm_postgresql_flexible_server" "this" {
  count = local.is_postgres ? 1 : 0

  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name

  administrator_login    = var.administrator_login
  administrator_password = var.administrator_password

  sku_name          = local.sku_name
  version           = var.engine_version
  storage_mb        = var.storage_gb * 1024
  auto_grow_enabled = true

  backup_retention_days = var.backup_retention_days

  delegated_subnet_id = var.delegated_subnet_id
  private_dns_zone_id = var.private_dns_zone_id

  public_network_access_enabled = local.private_access ? false : var.public_network_access_enabled

  dynamic "high_availability" {
    for_each = var.high_availability_mode == "Disabled" ? [] : [1]

    content {
      mode = var.high_availability_mode
    }
  }

  tags = local.tags
}

resource "azurerm_mysql_flexible_server" "this" {
  count = local.is_postgres ? 0 : 1

  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name

  administrator_login    = var.administrator_login
  administrator_password = var.administrator_password

  sku_name = local.sku_name
  version  = var.engine_version

  storage {
    size_gb           = var.storage_gb
    auto_grow_enabled = true
  }

  backup_retention_days = var.backup_retention_days

  delegated_subnet_id = var.delegated_subnet_id
  private_dns_zone_id = var.private_dns_zone_id

  # Note: the MySQL resource names this argument differently from PostgreSQL.
  public_network_access = local.private_access ? false : var.public_network_access_enabled

  dynamic "high_availability" {
    for_each = var.high_availability_mode == "Disabled" ? [] : [1]

    content {
      mode = var.high_availability_mode
    }
  }

  tags = local.tags
}

# Firewall rules for public access. Entries may be single IPs or CIDRs;
# cidrhost() expands CIDRs to their first/last address, single IPs pass through.
resource "azurerm_postgresql_flexible_server_firewall_rule" "this" {
  for_each = local.is_postgres ? local.firewall_rules : {}

  name             = each.key
  server_id        = azurerm_postgresql_flexible_server.this[0].id
  start_ip_address = try(cidrhost(each.value, 0), each.value)
  end_ip_address   = try(cidrhost(each.value, -1), each.value)
}

resource "azurerm_mysql_flexible_server_firewall_rule" "this" {
  for_each = local.is_postgres ? {} : local.firewall_rules

  name                = each.key
  resource_group_name = var.resource_group_name
  server_name         = azurerm_mysql_flexible_server.this[0].name
  start_ip_address    = try(cidrhost(each.value, 0), each.value)
  end_ip_address      = try(cidrhost(each.value, -1), each.value)
}
