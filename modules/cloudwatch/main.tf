# CloudWatch Log Group for Application Logs
resource "aws_cloudwatch_log_group" "app" {
  name              = "/aws/${var.project_name}/application"
  retention_in_days = 14

  tags = merge(
    var.tags,
    {
      Name        = "${var.project_name}-app-logs"
      Environment = var.environment
    }
  )
}

# CloudWatch Alarm - ALB Unhealthy Hosts
resource "aws_cloudwatch_metric_alarm" "unhealthy_hosts" {
  alarm_name          = "${var.project_name}-unhealthy-hosts"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "UnHealthyHostCount"
  namespace           = "AWS/ApplicationELB"
  period              = "300"
  statistic           = "Average"
  threshold           = "0"
  alarm_description   = "Alert when unhealthy hosts detected"
  treat_missing_data  = "notBreaching"

  dimensions = {
    TargetGroup  = "targetgroup/${var.alb_target_group}/*"
    LoadBalancer = "app/*"
  }

  tags = merge(
    var.tags,
    {
      Name        = "${var.project_name}-unhealthy-hosts"
      Environment = var.environment
    }
  )
}

# CloudWatch Alarm - RDS CPU Utilization
resource "aws_cloudwatch_metric_alarm" "rds_cpu" {
  alarm_name          = "${var.project_name}-rds-high-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/RDS"
  period              = "300"
  statistic           = "Average"
  threshold           = "80"
  alarm_description   = "Alert when RDS CPU is high"

  dimensions = {
    DBInstanceIdentifier = var.rds_db_instance
  }

  tags = merge(
    var.tags,
    {
      Name        = "${var.project_name}-rds-high-cpu"
      Environment = var.environment
    }
  )
}

# CloudWatch Alarm - RDS Database Connections
resource "aws_cloudwatch_metric_alarm" "rds_connections" {
  alarm_name          = "${var.project_name}-rds-high-connections"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "DatabaseConnections"
  namespace           = "AWS/RDS"
  period              = "300"
  statistic           = "Average"
  threshold           = "80"
  alarm_description   = "Alert when RDS connections are high"

  dimensions = {
    DBInstanceIdentifier = var.rds_db_instance
  }

  tags = merge(
    var.tags,
    {
      Name        = "${var.project_name}-rds-high-connections"
      Environment = var.environment
    }
  )
}

# CloudWatch Alarm - RDS Storage Space
resource "aws_cloudwatch_metric_alarm" "rds_storage" {
  alarm_name          = "${var.project_name}-rds-low-storage"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "FreeStorageSpace"
  namespace           = "AWS/RDS"
  period              = "300"
  statistic           = "Average"
  threshold           = "1073741824"  # 1 GB in bytes
  alarm_description   = "Alert when RDS free storage is low"

  dimensions = {
    DBInstanceIdentifier = var.rds_db_instance
  }

  tags = merge(
    var.tags,
    {
      Name        = "${var.project_name}-rds-low-storage"
      Environment = var.environment
    }
  )
}

# CloudWatch Alarm - Target Response Time
resource "aws_cloudwatch_metric_alarm" "response_time" {
  alarm_name          = "${var.project_name}-high-response-time"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "TargetResponseTime"
  namespace           = "AWS/ApplicationELB"
  period              = "300"
  statistic           = "Average"
  threshold           = "1"
  alarm_description   = "Alert when response time is high"

  dimensions = {
    TargetGroup  = "targetgroup/${var.alb_target_group}/*"
    LoadBalancer = "app/*"
  }

  tags = merge(
    var.tags,
    {
      Name        = "${var.project_name}-high-response-time"
      Environment = var.environment
    }
  )
}

# CloudWatch Dashboard
resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "${var.project_name}-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      {
        type = "metric"
        properties = {
          metrics = [
            ["AWS/EC2", "CPUUtilization", { stat = "Average" }],
            ["AWS/ApplicationELB", "TargetResponseTime", { stat = "Average" }],
            ["AWS/ApplicationELB", "UnHealthyHostCount", { stat = "Sum" }],
            ["AWS/RDS", "CPUUtilization", { stat = "Average" }],
            ["AWS/RDS", "DatabaseConnections", { stat = "Average" }],
            ["AWS/RDS", "FreeStorageSpace", { stat = "Average" }]
          ]
          period = 300
          stat   = "Average"
          region = data.aws_region.current.name
          title  = "Application Metrics"
        }
      }
    ]
  })
}

# Data source to get current region
data "aws_region" "current" {}

# SNS Topic for Alarms (optional)
resource "aws_sns_topic" "alarms" {
  name = "${var.project_name}-alarms"

  tags = merge(
    var.tags,
    {
      Name        = "${var.project_name}-alarms"
      Environment = var.environment
    }
  )
}

resource "aws_sns_topic_subscription" "alarms" {
  topic_arn = aws_sns_topic.alarms.arn
  protocol  = "email"
  endpoint  = "your-email@example.com"  # Replace with actual email
}
