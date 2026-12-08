resource "azurerm_consumption_budget_resource_group" "primary" {
  count             = var.enable_budget_alerts ? 1 : 0
  name              = "budget-${var.environment}"
  resource_group_id = azurerm_resource_group.rg_primary.id

  amount     = 5
  time_grain = "Monthly"

  time_period {
    start_date = formatdate("YYYY-MM-01'T'00:00:00Z", timestamp())
  }

  notification {
    enabled        = true
    threshold      = 80.0
    operator       = "GreaterThan"
    threshold_type = "Actual"
    contact_emails = [var.billing_email]
  }

  lifecycle {
    ignore_changes = [time_period]
  }
}