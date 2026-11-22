variable "cluster_name" {
  description = "Name of the ECS cluster to monitor"
  type        = string
}

variable "service_names" {
  description = "Map of logical service keys to ECS service names"
  type        = map(string)
}

variable "enable_cpu_alarm" {
  description = "Whether to create ECS CPU utilization alarms"
  type        = bool
  default     = false
}

variable "alb_arn" {
  description = "ARN of the Application Load Balancer"
  type        = string
}

variable "target_group_arns" {
  description = "Target Group ARNs mapped by service name"
  type        = map(string)
}

variable "enable_unhealthy_target_alarm" {
  description = "Whether to create unhealthy target alarms"
  type        = bool
  default     = false
}

variable "enable_5xx_alarms" {
  description = "Whether to create ALB and target HTTP 5xx alarms"
  type        = bool
  default     = false
}

variable "enable_dashboard" {
  description = "Whether to create the CloudWatch overview dashboard"
  type        = bool
  default     = false
}
