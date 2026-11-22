resource "aws_ecs_cluster" "main" {
  name = "microservices-devops-${var.environment}-ecs-cluster"
  setting {
    name  = "containerInsights"
    value = "enabled"
  }
}

resource "aws_ecs_task_definition" "this" {
  for_each = var.services

  family = "${each.key}-${var.environment}"

  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]

  cpu    = each.value.cpu
  memory = each.value.memory

  execution_role_arn = aws_iam_role.task_execution[each.key].arn
  task_role_arn      = aws_iam_role.task[each.key].arn

  container_definitions = jsonencode([
    {
      name      = each.key
      image     = each.value.image
      essential = true

      portMappings = [
        {
          containerPort = each.value.port
          protocol      = "tcp"
        }
      ]

      environment = [
        {name = "KAFKA_BROKERS", value = tostring(var.brokers_sasl_iam)},
        {name = "DATABASE_URI", value = tostring(each.value.database_uri)}
      ]
    }
  ])
}

resource "aws_ecs_service" "this" {
  for_each = var.services

  name = "${each.key}-${var.environment}"

  cluster = aws_ecs_cluster.main.id

  task_definition = aws_ecs_task_definition.this[each.key].arn

  desired_count = each.value.desired_count

  launch_type = "FARGATE"

  network_configuration {
    subnets = var.public_subnet_ids

    security_groups = [
      var.ecs_sg_id
    ]

    assign_public_ip = true
  }

  load_balancer {
    target_group_arn = var.target_group_arns[each.key]

    container_name = each.key

    container_port = each.value.port
  }
}