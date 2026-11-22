/**
  This section declares Security Group for Tasks in ECS
*/
resource "aws_security_group" "ecs" {
  name        = "ecs-${var.environment}-security-group"
  description = "Security group for ECS tasks"
  vpc_id      = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "task_from_alb" {
  for_each = toset([for p in var.container_ports : tostring(p)])
  security_group_id = aws_security_group.ecs.id
  description       = "Traffic from ALB to ECS tasks"

  ip_protocol                  = "tcp"
  from_port                    = tonumber(each.value)
  to_port                      = tonumber(each.value)
  referenced_security_group_id = aws_security_group.alb.id
}

resource "aws_vpc_security_group_egress_rule" "ecs" {
  security_group_id = aws_security_group.ecs.id

  ip_protocol = "-1"
  cidr_ipv4   = "0.0.0.0/0"
}

/**
  This section declares Security Group for MSK
*/
resource "aws_security_group" "msk" {
  name        = "msk-${var.environment}-security-group"
  description = "Security group for MSK cluster"
  vpc_id      = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "msk_from_ecs" {
  security_group_id = aws_security_group.msk.id
  description       = "Traffic from ECS tasks to MSK"

  ip_protocol                  = "tcp"
  from_port                    = 9098
  to_port                      = 9098
  referenced_security_group_id = aws_security_group.ecs.id // Only accept traffic from ecs tasks
}

resource "aws_vpc_security_group_egress_rule" "msk" {
  security_group_id = aws_security_group.msk.id

  ip_protocol = "-1"
  cidr_ipv4   = "0.0.0.0/0"
}

/**
  This section declares Security Group for Application LoadBalancer
*/
resource "aws_security_group" "alb" {
  name        = "alb-${var.environment}-security-group"
  description = "Security group for Application LoadBalancer in ${var.environment} environment"
  vpc_id      = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id
  description       = "Traffic from Internet to ALB"

  ip_protocol = "tcp"
  from_port   = 80
  to_port     = 80
  cidr_ipv4   = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "alb_to_task" {
  for_each = toset([for p in var.container_ports : tostring(p)])
  security_group_id = aws_security_group.alb.id
  description       = "ALB traffic to ECS tasks"

  ip_protocol                  = "tcp"
  from_port                    = tonumber(each.value)
  to_port                      = tonumber(each.value)
  referenced_security_group_id = aws_security_group.ecs.id
}