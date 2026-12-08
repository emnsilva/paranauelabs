resource "oci_budget_budget" "budget" {
  count          = var.enable_budget_alerts ? 1 : 0
  compartment_id = var.tenancy_ocid
  display_name   = "budget-${var.environment}"
  amount         = 5
  reset_period   = "MONTHLY"
  target_type    = "COMPARTMENT"
  targets        = [var.compartment_ocid]
}

resource "oci_budget_alert_rule" "alert" {
  count          = var.enable_budget_alerts ? 1 : 0
  budget_id      = oci_budget_budget.budget[0].id
  display_name   = "alert-80-${var.environment}"
  type           = "ACTUAL"
  threshold      = 80
  threshold_type = "PERCENTAGE"
  recipients     = var.billing_email
}