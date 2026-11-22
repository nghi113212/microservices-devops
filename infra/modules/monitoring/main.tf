resource "aws_cloudwatch_metric_alarm" "ecs_cpu_high" {
  for_each = var.enable_cpu_alarm ? var.service_names : {}

  alarm_name = "${each.key}-cpu-high-alarm"

  alarm_description = "ECS service CPU utilization is above 80% for 5 consecutive minutes."

  namespace   = "AWS/ECS"
  metric_name = "CPUUtilization"
  statistic = "Average"
  period    = 60
  unit      = "Percent"
  comparison_operator = "GreaterThanThreshold"
  threshold           = 80
  evaluation_periods  = 5
  datapoints_to_alarm = 5
  treat_missing_data = "notBreaching"

  dimensions = {
    ClusterName = var.cluster_name
    ServiceName = each.value
  }
}

resource "aws_cloudwatch_metric_alarm" "unhealthy_target" {
  for_each = var.enable_unhealthy_target_alarm ? var.target_group_arns : {}

  alarm_name = "${var.cluster_name}-${each.key}-unhealthy-target"

  alarm_description = "At least one unhealthy target detected in the Target Group."

  namespace   = "AWS/ApplicationELB"
  metric_name = "UnHealthyHostCount"

  dimensions = {
    LoadBalancer = split("loadbalancer/", var.alb_arn)[1]
    TargetGroup  = split("targetgroup/", each.value)[1]
  }

  statistic = "Maximum"
  period    = 60
  unit      = "Count"

  comparison_operator = "GreaterThanOrEqualToThreshold"
  threshold           = 1

  evaluation_periods  = 1
  datapoints_to_alarm = 1

  treat_missing_data = "notBreaching"
}

resource "aws_cloudwatch_metric_alarm" "alb_5xx" {
  count = var.enable_5xx_alarms ? 1 : 0

  alarm_name = "${var.cluster_name}-alb-5xx"

  alarm_description = "The ALB is returning HTTP 5xx errors."

  namespace   = "AWS/ApplicationELB"
  metric_name = "HTTPCode_ELB_5XX_Count"

  dimensions = {
    LoadBalancer = split("loadbalancer/", var.alb_arn)[1]
  }

  statistic = "Sum"
  period    = 60
  unit      = "Count"

  comparison_operator = "GreaterThanOrEqualToThreshold"
  threshold           = 1

  evaluation_periods  = 1
  datapoints_to_alarm = 1

  treat_missing_data = "notBreaching"
}


resource "aws_cloudwatch_dashboard" "overview" {
  count = var.enable_dashboard ? 1 : 0

  dashboard_name = "${var.cluster_name}-overview"

  
  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6

        properties = {
          title  = "ECS Service CPU Utilization"
          view   = "timeSeries"
          region = "ap-southeast-1"
          period = 60
          stat   = "Average"

          metrics = [
            for service_key, service_name in var.service_names : [
              "AWS/ECS",
              "CPUUtilization",
              "ClusterName",
              var.cluster_name,
              "ServiceName",
              service_name
            ]
          ]
        }
      },
      
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6

        properties = {
          title  = "ECS Service Memory Utilization"
          view   = "timeSeries"
          region = "ap-southeast-1"
          period = 60
          stat   = "Average"

          metrics = [
            for service_key, service_name in var.service_names : [
              "AWS/ECS",
              "MemoryUtilization",
              "ClusterName",
              var.cluster_name,
              "ServiceName",
              service_name
            ]
          ]
        }
      },
      
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 24
        height = 6

        properties = {
          title  = "ECS Service Task Counts"
          view   = "timeSeries"
          region = "ap-southeast-1"
          period = 60
          stat   = "Average"
          
          
          metrics = concat(
            [
              for service_key, service_name in var.service_names : [
                "ECS/ContainerInsights",
                "RunningTaskCount",
                "ClusterName",
                var.cluster_name,
                "ServiceName",
                service_name
              ]
            ],
            [
              for service_key, service_name in var.service_names : [
                "ECS/ContainerInsights",
                "DesiredTaskCount",
                "ClusterName",
                var.cluster_name,
                "ServiceName",
                service_name
              ]
            ]
          )
        }
      },
      
      {
        type   = "metric"
        x      = 0
        y      = 12
        width  = 12
        height = 6

        properties = {
          title  = "ALB Request Count"
          view   = "timeSeries"
          region = "ap-southeast-1"
          period = 60
          stat   = "Sum"

          metrics = [
            [
              "AWS/ApplicationELB",
              "RequestCount",
              "LoadBalancer",
              split("loadbalancer/", var.alb_arn)[1]
            ]
          ]
        }
      },
      
      {
        type   = "metric"
        x      = 12
        y      = 12
        width  = 12
        height = 6

        properties = {
          title  = "ALB Target Response Time"
          view   = "timeSeries"
          region = "ap-southeast-1"
          period = 60
          stat   = "Average"

          metrics = [
            [
              "AWS/ApplicationELB",
              "TargetResponseTime",
              "LoadBalancer",
              split("loadbalancer/", var.alb_arn)[1]
            ]
          ]

          yAxis = {
            left = {
              label = "Seconds"
            }
          }
        }
      },
      
      {
        type   = "metric"
        x      = 0
        y      = 18
        width  = 12
        height = 6

        properties = {
          title  = "ALB HTTP 5xx Errors"
          view   = "timeSeries"
          region = "ap-southeast-1"
          period = 60
          stat   = "Sum"

          metrics = [
            [
              "AWS/ApplicationELB",
              "HTTPCode_ELB_5XX_Count",
              "LoadBalancer",
              split("loadbalancer/", var.alb_arn)[1]
            ]
          ]

          yAxis = {
            left = {
              label = "Error Count"
              min   = 0
            }
          }
        }
      },
      
      {
        type   = "metric"
        x      = 12
        y      = 18
        width  = 12
        height = 6

        properties = {
          title  = "ALB Target Health"
          view   = "timeSeries"
          region = "ap-southeast-1"
          period = 60
          stat   = "Average"

          
          metrics = concat(
            [
              for service_key, target_group_arn in var.target_group_arns : [
                "AWS/ApplicationELB",
                "HealthyHostCount",
                "LoadBalancer",
                split("loadbalancer/", var.alb_arn)[1],
                "TargetGroup",
                split("targetgroup/", target_group_arn)[1]
              ]
            ],
            [
              for service_key, target_group_arn in var.target_group_arns : [
                "AWS/ApplicationELB",
                "UnHealthyHostCount",
                "LoadBalancer",
                split("loadbalancer/", var.alb_arn)[1],
                "TargetGroup",
                split("targetgroup/", target_group_arn)[1]
              ]
            ]
          )

        }
      },
    ]
  })
}
