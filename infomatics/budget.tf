resource "aws_budgets_budget" "account_budget" {
  name         = "${local.project_name}-${local.environment}-Budget"
  budget_type  = "COST"
  limit_amount = "167"
  limit_unit   = "USD"
  time_unit    = "DAILY"
  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 90
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = [var.monitoring_email]
  }
  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 120
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = [var.monitoring_email]
  }
  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 150
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = [var.monitoring_email]
  }
}

resource "aws_ce_anomaly_monitor" "monitor" {
  name              = "${local.project_name}-Cost-Monitor"
  monitor_type      = "DIMENSIONAL"
  monitor_dimension = "SERVICE"
}

resource "aws_ce_anomaly_subscription" "subscription" {
  name      = "${local.project_name}-Cost-Monitor-Subscription"
  frequency = "DAILY"

  monitor_arn_list = [
    aws_ce_anomaly_monitor.monitor.arn
  ]

  subscriber {
    type    = "EMAIL"
    address = "impl@cloudworkmates.com"
  }

  threshold_expression {
    dimension {
      key           = "ANOMALY_TOTAL_IMPACT_ABSOLUTE"
      match_options = ["GREATER_THAN_OR_EQUAL"]
      values        = [252*0.0333]
    }
  }
}