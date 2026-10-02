locals {
  environments = toset(["staging", "production"])
}

//arn:aws:ecs:ap-southeast-1:878585013121:service/microservices-devops-staging-ecs-cluster/frontend-staging
//"arn:${var.aws_partition}:ecs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:service/${var.cluster_names[environment]}/${service_name}-${environment}"
locals {
  service_names = [
    "product-service",
    "order-service",
    "inventory-service",
    "frontend",
  ]

  ecs_service_arns = {
    for environment in local.environments :
    environment => [
      for service_name in local.service_names :
      "arn:${var.aws_partition}:ecs:${var.aws_region}:${var.aws_account_id}:service/microservices-devops-${environment}-ecs-cluster/${service_name}-${environment}"
    ]
  }
}

data "aws_iam_policy_document" "trust" {
  for_each = local.environments

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["${var.subject_claim_prefix}:environment:${each.key}"]
    }
  }
}

resource "aws_iam_role" "deployment" {
  for_each = local.environments

  name                 = "microservices-devops-${each.key}-deployment-role"
  description          = "GitHub Actions deployment role for the ${each.key} environment."
  assume_role_policy   = data.aws_iam_policy_document.trust[each.key].json
  max_session_duration = 3600
}

data "aws_iam_policy_document" "deployment" {
  for_each = local.environments

  statement{
    sid    = "EcrAuthorization"
    effect = "Allow"
    actions = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    sid    = "EcrImageRead"
    effect = "Allow"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:BatchGetImage",
      "ecr:DescribeImages",
      "ecr:GetDownloadUrlForLayer",
      "ecr:ListImages",
    ]
    resources = [var.ecr_repository_arn]
  }

  dynamic "statement" {
    for_each = each.key == "staging" ? [1] : []
    content {
      sid    = "EcrImagePush"
      effect = "Allow"
      actions = [
        "ecr:CompleteLayerUpload",
        "ecr:InitiateLayerUpload",
        "ecr:PutImage",
        "ecr:UploadLayerPart",
      ]
      resources = [var.ecr_repository_arn]
    }
  }

  statement {
    sid    = "EcsDeployment"
    effect = "Allow"
    actions = [
      "ecs:DescribeServices",
      "ecs:UpdateService",
    ]
    resources = local.ecs_service_arns[each.key]
  }

  statement {
    sid = "EcsClusterRead"
    effect = "Allow"
    actions = [
      "ecs:DescribeClusters"
    ]
    resources = ["arn:${var.aws_partition}:ecs:${var.aws_region}:${var.aws_account_id}:cluster/microservices-devops-${each.key}-ecs-cluster"]
  }

  statement {
    sid = "TaskRead"
    effect = "Allow"
    actions = [
      "ecs:DescribeTasks"
    ]
    resources = ["arn:${var.aws_partition}:ecs:${var.aws_region}:${var.aws_account_id}:task/microservices-devops-${each.key}-ecs-cluster/*"]
  }

  statement{
    sid = "EcsTaskList"
    effect = "Allow"
    actions = [
      "ecs:ListTasks"
    ]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "ecs:cluster"
      values   = ["arn:${var.aws_partition}:ecs:${var.aws_region}:${var.aws_account_id}:cluster/microservices-devops-${each.key}-ecs-cluster"]
    }
  }

  statement {
    sid = "EcsTaskDefinition"
    effect = "Allow"
    actions = [
      "ecs:DescribeTaskDefinition",
      "ecs:ListTaskDefinitions",
      "ecs:RegisterTaskDefinition",
    ]
    resources = ["*"]
  }
  
  statement {
    sid = "PassTaskRoles"
    effect = "Allow"
    actions = [
      "iam:PassRole"
    ]
    resources = [
      "arn:${var.aws_partition}:iam::${var.aws_account_id}:role/microservices-devops-*-${each.key}-task-execution-role",
      "arn:${var.aws_partition}:iam::${var.aws_account_id}:role/microservices-devops-*-${each.key}-task-role"
    ]

    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"
      values   = ["ecs-tasks.amazonaws.com"]
    }
  }

  statement {
    sid    = each.key == "staging" ? "ApproveImageDigest" : "ReadApprovedImageDigest"
    effect = "Allow"
    actions = each.key == "staging" ? [
      "ssm:GetParameter",
      "ssm:PutParameter",
      ] : [
      "ssm:GetParameter",
    ]
    resources = [var.approved_image_parameter_arn]
  }
}

resource "aws_iam_role_policy" "deployment" {
  for_each = local.environments

  name   = "microservices-devops-${each.key}-deployment-policy"
  role   = aws_iam_role.deployment[each.key].id
  policy = data.aws_iam_policy_document.deployment[each.key].json
}

