

locals {
  activity_log_categories = [
    "Administrative", "Security", "ServiceHealth", "Alert",
    "Recommendation", "Policy", "Autoscale", "ResourceHealth",
  ]
}

resource "azurerm_log_analytics_workspace" "platform" {
  name                         = "log-platform-san"
  location                     = azurerm_resource_group.management.location
  resource_group_name          = azurerm_resource_group.management.name
  sku                          = "PerGB2018"
  retention_in_days            = 30
  daily_quota_gb               = 0.1
  local_authentication_enabled = false

  tags = {
    environment = "platform"
    managed_by  = "terraform"
    layer       = "management"
  }
}


resource "azurerm_monitor_diagnostic_setting" "activity_log" {
  name                       = "diag-activity-to-log"
  target_resource_id         = data.azurerm_subscription.current.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.platform.id

  dynamic "enabled_log" {
    for_each = local.activity_log_categories
    content {
      category = enabled_log.value
    }
  }
}

resource "azurerm_resource_group" "management" {
  name     = "rg-management"
  location = "southafricanorth"

  tags = {
    environment = "platform"
    managed_by  = "terraform"
    layer       = "management"
  }
}

resource "azurerm_monitor_action_group" "platform" {
  name                = "ag-platform"
  resource_group_name = azurerm_resource_group.management.name
  short_name          = "platform"

  email_receiver {
    name                    = "email-platform-owner"
    email_address           = var.alert_email
    use_common_alert_schema = true
  }

  tags = {
    environment = "platform"
    managed_by  = "terraform"
    layer       = "management"
  }
}

resource "azurerm_consumption_budget_subscription" "platform" {
  name            = "budget-platform-monthly"
  subscription_id = data.azurerm_subscription.current.id
  amount          = 6
  time_grain      = "Monthly"

  time_period {
    start_date = "2026-12-01T00:00:00Z"
  }

  notification {
    enabled        = true
    operator       = "GreaterThanOrEqualTo"
    threshold      = 50
    threshold_type = "Actual"
    contact_groups = [azurerm_monitor_action_group.platform.id]
  }

  notification {
    enabled        = true
    operator       = "GreaterThanOrEqualTo"
    threshold      = 100
    threshold_type = "Actual"
    contact_groups = [azurerm_monitor_action_group.platform.id]
  }

  notification {
    enabled        = true
    operator       = "GreaterThanOrEqualTo"
    threshold      = 100
    threshold_type = "Forecasted"
    contact_groups = [azurerm_monitor_action_group.platform.id]
  }
}