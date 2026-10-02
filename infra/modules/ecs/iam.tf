data "aws_iam_policy_document" "ecs_tasks_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "msk_access" {
  for_each = {
    for name, service in var.services:
    name => service
    if service.msk_enabled
  }

  statement {
    effect = "Allow"
    actions = ["kafka-cluster:Connect"]
    resources = [var.msk_cluster_arn]
  }

  dynamic "statement" {
    for_each = length(each.value.msk_topic_actions) > 0 ? [1] : []

    content {
      effect = "Allow"
      actions = each.value.msk_topic_actions
      resources = ["${var.msk_topic_arn_prefix}/*"]
    }
  }

  dynamic "statement" {
    for_each = length(each.value.msk_group_actions) > 0 ? [1] : []
    content {
      effect = "Allow"
      actions = each.value.msk_group_actions
      resources = ["${var.msk_group_arn_prefix}/*"]
    }
  }
}

resource "aws_iam_role" "task_execution" {
  for_each = var.services
  name               = "microservices-devops-${each.key}-${var.environment}-task-execution-role"
  assume_role_policy = data.aws_iam_policy_document.ecs_tasks_trust.json
}

resource "aws_iam_role_policy_attachment" "task_execution" {
  for_each = var.services
  role       = aws_iam_role.task_execution[each.key].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_iam_role" "task" {
  for_each = var.services
  name               = "microservices-devops-${each.key}-${var.environment}-task-role"
  assume_role_policy = data.aws_iam_policy_document.ecs_tasks_trust.json
}

resource "aws_iam_role_policy" "msk_access" {
  for_each = { 
    for name, service in var.services :
    name => service
    if service.msk_enabled
  }
  name = "microservices-devops-${each.key}-${var.environment}-msk-access"
  role = aws_iam_role.task[each.key].id
  policy = data.aws_iam_policy_document.msk_access[each.key].json
}



