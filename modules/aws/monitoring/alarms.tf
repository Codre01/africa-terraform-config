locals {
  alarm_actions = [aws_sns_topic.alarms.arn]
}

# Baseline alarms are created only for resources whose identifiers are passed
# in, so the module stays useful for stacks that use a subset of modules.
resource "aws_cloudwatch_metric_alarm" "alb_5xx" {
  count = var.alb_arn_suffix == null ? 0 : 1

  alarm_name        = "${var.name}-alb-5xx"
  alarm_description = "ALB target 5xx errors above threshold"

  namespace   = "AWS/ApplicationELB"
  metric_name = "HTTPCode_Target_5XX_Count"
  dimensions  = { LoadBalancer = var.alb_arn_suffix }

  statistic           = "Sum"
  period              = 60
  evaluation_periods  = 2
  threshold           = 10
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "missing"

  alarm_actions = local.alarm_actions

  tags = local.tags
}

resource "aws_cloudwatch_metric_alarm" "asg_cpu" {
  count = var.asg_name == null ? 0 : 1

  alarm_name        = "${var.name}-asg-cpu-high"
  alarm_description = "ASG average CPU above 80%"

  namespace   = "AWS/EC2"
  metric_name = "CPUUtilization"
  dimensions  = { AutoScalingGroupName = var.asg_name }

  statistic           = "Average"
  period              = 300
  evaluation_periods  = 2
  threshold           = 80
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "missing"

  alarm_actions = local.alarm_actions

  tags = local.tags
}

resource "aws_cloudwatch_metric_alarm" "rds_cpu" {
  count = var.db_instance_identifier == null ? 0 : 1

  alarm_name        = "${var.name}-rds-cpu-high"
  alarm_description = "RDS CPU above threshold"

  namespace   = "AWS/RDS"
  metric_name = "CPUUtilization"
  dimensions  = { DBInstanceIdentifier = var.db_instance_identifier }

  statistic           = "Average"
  period              = 300
  evaluation_periods  = 2
  threshold           = var.rds_cpu_threshold
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "missing"

  alarm_actions = local.alarm_actions

  tags = local.tags
}

resource "aws_cloudwatch_metric_alarm" "rds_free_storage" {
  count = var.db_instance_identifier == null ? 0 : 1

  alarm_name        = "${var.name}-rds-free-storage-low"
  alarm_description = "RDS free storage below threshold"

  namespace   = "AWS/RDS"
  metric_name = "FreeStorageSpace"
  dimensions  = { DBInstanceIdentifier = var.db_instance_identifier }

  statistic           = "Average"
  period              = 300
  evaluation_periods  = 2
  threshold           = var.rds_free_storage_threshold_bytes
  comparison_operator = "LessThanThreshold"
  treat_missing_data  = "missing"

  alarm_actions = local.alarm_actions

  tags = local.tags
}

# One dashboard widget per configured resource; the dashboard is only created
# when at least one resource identifier is provided.
locals {
  dashboard_widgets = concat(
    var.alb_arn_suffix == null ? [] : [{
      type = "metric", x = 0, y = 0, width = 12, height = 6
      properties = {
        title  = "ALB target 5xx errors"
        region = data.aws_region.current.region
        metrics = [[
          "AWS/ApplicationELB", "HTTPCode_Target_5XX_Count",
          "LoadBalancer", var.alb_arn_suffix,
          { stat = "Sum", period = 60 }
        ]]
      }
    }],
    var.asg_name == null ? [] : [{
      type = "metric", x = 12, y = 0, width = 12, height = 6
      properties = {
        title  = "ASG CPU utilization"
        region = data.aws_region.current.region
        metrics = [[
          "AWS/EC2", "CPUUtilization",
          "AutoScalingGroupName", var.asg_name,
          { stat = "Average", period = 300 }
        ]]
      }
    }],
    var.db_instance_identifier == null ? [] : [{
      type = "metric", x = 0, y = 6, width = 12, height = 6
      properties = {
        title  = "RDS CPU and free storage"
        region = data.aws_region.current.region
        metrics = [
          ["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", var.db_instance_identifier, { stat = "Average", period = 300 }],
          [".", "FreeStorageSpace", ".", ".", { stat = "Average", period = 300, yAxis = "right" }]
        ]
      }
    }]
  )
}

resource "aws_cloudwatch_dashboard" "this" {
  count = length(local.dashboard_widgets) > 0 ? 1 : 0

  dashboard_name = "${var.name}-overview"
  dashboard_body = jsonencode({ widgets = local.dashboard_widgets })
}
