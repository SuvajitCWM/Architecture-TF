###############################################
# CloudWatch Monitoring and Alarms
###############################################

# SNS Topic for CloudWatch Alarms
resource "aws_sns_topic" "cloudwatch_alarms" {
  name = "${local.project_name}-${local.environment}-SNS"

  tags = {
    Name = "${local.project_name}-${local.environment}-SNS"
  }
}

# Data source to find CWMNotification Lambda function
data "aws_lambda_functions" "cwm_notification" {}

locals {
  cwm_lambda_name = [
    for func in data.aws_lambda_functions.cwm_notification.function_names :
    func if can(regex("^CWMNotification", func))
  ][0]
}

# SNS Topic Subscription
resource "aws_sns_topic_subscription" "lambda_notification" {
  topic_arn = aws_sns_topic.cloudwatch_alarms.arn
  protocol  = "lambda"
  endpoint  = "arn:aws:lambda:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:function:${local.cwm_lambda_name}"
}

###############################################
# EC2 CPU and Memory Alarms (85% & 95%)
###############################################

# CPU and Memory Alarms for all EC2 instances
resource "aws_cloudwatch_metric_alarm" "ec2_resource_alarms" {
  for_each = {
    for combination in flatten([
      for instance_key, instance in local.ec2_instances : [
        for metric_key, metric_config in local.alarm_configs : [
          for severity, config in metric_config : {
            key         = "${instance_key}-${metric_key}-${severity}"
            instance    = instance
            metric_key  = metric_key
            severity    = severity
            config      = config
            enabled     = metric_key == "cpu" ? true : var.enable_memory_disk_alarms
          } if metric_key != "disk"  # Exclude disk from this loop, handle separately
        ]
      ]
    ]) : combination.key => combination if combination.enabled
  }

  alarm_name          = "${each.value.instance.name}-${upper(each.value.metric_key)}-${each.value.config.threshold}%-ALARM"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = "1"
  metric_name         = each.value.metric_key == "memory" ? (each.value.instance.os_type == "windows" ? "Memory % Committed Bytes In Use" : "mem_used_percent") : each.value.config.metric_name
  namespace           = each.value.config.namespace
  period              = each.value.config.period
  statistic           = each.value.config.statistic
  threshold           = each.value.config.threshold
  alarm_description   = "This metric monitors ${each.value.config.description} for ${each.value.instance.name}"
  alarm_actions       = [aws_sns_topic.cloudwatch_alarms.arn]

  dimensions = {
    InstanceId = each.value.instance.instance_id
  }

  tags = {
    Name     = "${each.value.instance.name}-${upper(each.value.metric_key)}-${each.value.config.threshold}-ALARM"
  }
}

###############################################
# EC2 Disk Alarms (85% & 95%) - Handles Multiple Disks
###############################################

# Disk Alarms for all disks (including multiple disks for database)
resource "aws_cloudwatch_metric_alarm" "ec2_disk_alarms" {
  for_each = var.enable_memory_disk_alarms ? {
    for combination in flatten([
      for disk_key, disk_config in local.disk_monitoring_config : [
        for severity, config in local.alarm_configs.disk : {
          key         = "${disk_key}-disk-${severity}"
          disk        = disk_config
          severity    = severity
          config      = config
        }
      ]
    ]) : combination.key => combination
  } : {}

  alarm_name          = "${each.value.disk.instance_name}-${upper(each.value.disk.volume_type)}-DISK-${each.value.config.threshold}%-ALARM"
  comparison_operator = each.value.disk.os_type == "windows" ? "LessThanOrEqualToThreshold" : "GreaterThanOrEqualToThreshold"
  evaluation_periods  = "1"
  metric_name         = each.value.disk.os_type == "windows" ? "LogicalDisk % Free Space" : "disk_used_percent"
  namespace           = each.value.config.namespace
  period              = each.value.config.period
  statistic           = each.value.config.statistic
  threshold           = each.value.disk.os_type == "windows" ? (100 - each.value.config.threshold) : each.value.config.threshold
  alarm_description   = "This metric monitors ${each.value.config.description} for ${each.value.disk.instance_name} ${each.value.disk.volume_type} disk"
  alarm_actions       = [aws_sns_topic.cloudwatch_alarms.arn]

  dimensions = each.value.disk.os_type == "windows" ? {
    InstanceId = each.value.disk.instance_id
    instance   = each.value.disk.filesystem
    objectname = "LogicalDisk"
  } : {
    InstanceId = each.value.disk.instance_id
    path       = each.value.disk.mount_path
    device     = each.value.disk.filesystem
    fstype     = "xfs"
  }

  tags = {
    Name       = "${each.value.disk.instance_name}-${upper(each.value.disk.volume_type)}-DISK-${each.value.config.threshold}-ALARM"
  }
}

###############################################
# EC2 Status Check Alarms
###############################################

# Instance and System Status Check Alarms
resource "aws_cloudwatch_metric_alarm" "ec2_status_check_alarms" {
  for_each = {
    for combination in flatten([
      for instance_key, instance in local.ec2_instances : [
        for check_key, check_config in local.status_check_alarms : {
          key      = "${instance_key}-${check_key}-status-check"
          instance = instance
          check    = check_config
          type     = check_key
        }
      ]
    ]) : combination.key => combination
  }

  alarm_name          = "${each.value.instance.name}-${title(each.value.type)}-ALARM"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = "1"
  metric_name         = each.value.check.metric_name
  namespace           = each.value.check.namespace
  period              = each.value.check.period
  statistic           = each.value.check.statistic
  threshold           = each.value.check.threshold
  alarm_description   = "This metric monitors ${each.value.check.description} for ${each.value.instance.name}"
  alarm_actions       = [aws_sns_topic.cloudwatch_alarms.arn]

  dimensions = {
    InstanceId = each.value.instance.instance_id
  }

  tags = {
    Name = "${each.value.instance.name}-${title(each.value.type)}-ALARM"
  }
}

###############################################
# EBS Volume Status Check Alarms - Handles Multiple Volumes
###############################################

# EBS Volume Status Check Alarms for all volumes (including multiple for database)
resource "aws_cloudwatch_metric_alarm" "ebs_status_check_alarms" {
  for_each = var.enable_ebs_alarms ? local.ebs_volumes : {}

  alarm_name          = "${each.value.instance_name}-${upper(each.value.volume_type)}-StatusCheckFailed_AttachedEBS-ALARM"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = "1"
  metric_name         = "StatusCheckFailed_AttachedEBS"
  namespace           = "AWS/EC2"
  period              = "300"
  statistic           = "Maximum"
  threshold           = "1"
  alarm_description   = "This metric monitors EBS ${each.value.volume_type} volume status check for ${each.value.instance_name}"
  alarm_actions       = [aws_sns_topic.cloudwatch_alarms.arn]

  dimensions = {
    InstanceId = each.value.instance_id
  }

  tags = {
    Name       = "${each.value.instance_name}-${upper(each.value.volume_type)}-StatusCheckFailed_AttachedEBS-ALARM"
  }
}

###############################################
# EBS Volume IOPS Alarms
###############################################

# EBS Volume IOPS Alarms (Combined Read + Write)
resource "aws_cloudwatch_metric_alarm" "ebs_volume_iops_alarms" {
  for_each = var.enable_ebs_alarms ? local.ebs_volumes : {}

  alarm_name          = "${each.value.instance_name}-${upper(each.value.volume_type)}-VOLUMEIOPS-ALARM"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = "1"
  threshold           = 2000
  alarm_description   = "This metric monitors combined EBS volume IOPS (read + write operations) for ${each.value.instance_name} ${each.value.volume_type} volume"
  alarm_actions       = [aws_sns_topic.cloudwatch_alarms.arn]

  metric_query {
    id          = "e1"
    expression  = "m1 + m2"
    label       = "Total Volume IOPS"
    return_data = "true"
  }

  metric_query {
    id = "m1"
    metric {
      metric_name = "VolumeReadOps"
      namespace   = "AWS/EBS"
      period      = 300
      stat        = "Sum"
      dimensions = {
        VolumeId = each.value.volume_id
      }
    }
  }

  metric_query {
    id = "m2"
    metric {
      metric_name = "VolumeWriteOps"
      namespace   = "AWS/EBS"
      period      = 300
      stat        = "Sum"
      dimensions = {
        VolumeId = each.value.volume_id
      }
    }
  }

  tags = {
    Name       = "${each.value.instance_name}-${upper(each.value.volume_type)}-VOLUMEIOPS-ALARM"
  }
}

