resource "aws_security_group" "ecs" {
  name        = "ecs-${var.environment}-security-group"
  description = "Security group for ECS tasks"
  vpc_id      = var.vpc_id
}

resource "aws_security_group" "msk" {
  name        = "msk-${var.environment}-security-group"
  description = "Security group for MSK cluster"
  vpc_id      = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "msk_from_ecs" {
  security_group_id            = aws_security_group.msk.id
  referenced_security_group_id = aws_security_group.ecs.id

  ip_protocol = "tcp"
  from_port   = 9098
  to_port     = 9098
}

resource "aws_vpc_security_group_egress_rule" "msk" {
  security_group_id = aws_security_group.msk.id

  ip_protocol = "-1"
  cidr_ipv4   = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "ecs" {
  security_group_id = aws_security_group.ecs.id

  ip_protocol = "-1"
  cidr_ipv4   = "0.0.0.0/0"
}