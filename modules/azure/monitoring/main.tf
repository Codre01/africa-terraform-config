locals {
  tags = merge(var.tags, { Region = var.location })
}

resource "azurerm_log_analytics_workspace" "this" {
  name                = "${var.name}-logs"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = var.retention_in_days

  tags = local.tags
}

data "azurerm_subscription" "current" {}

# Streams the subscription-level Activity Log (control-plane operations:
# who did what, when) into the workspace.
resource "azurerm_monitor_diagnostic_setting" "activity_log" {
  count = var.enable_activity_log ? 1 : 0

  name                       = "${var.name}-activity-log"
  target_resource_id         = data.azurerm_subscription.current.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id

  dynamic "enabled_log" {
    for_each = toset(var.activity_log_categories)

    content {
      category = enabled_log.value
    }
  }
}

# Microsoft Defender for Cloud plans are subscription-scoped.
resource "azurerm_security_center_subscription_pricing" "this" {
  for_each = var.enable_defender ? toset(var.defender_plans) : toset([])

  resource_type = each.value
  tier          = var.defender_tier
}

resource "azurerm_security_center_contact" "this" {
  count = var.security_contact_email == null ? 0 : 1

  name                = "${var.name}-security-contact"
  email               = var.security_contact_email
  alert_notifications = true
  alerts_to_admins    = true
}
