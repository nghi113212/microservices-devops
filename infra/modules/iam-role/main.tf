locals {
  environments = toset(["staging", "production"])
}

data "aws_iam_policy_document" "trust" {
  for_each = local.environments

  statement {
    effect = "Allow"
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
      values   = ["repo:${var.github_owner}/${var.github_repo}:environment:${each.key}"]
    }
  }
}

resource "aws_iam_role" "deployment" {
  for_each = local.environments

  name                 = "microservices-devops-${each.key}-deployment-role"
  description          = "GitHub Actions deployment role for the ${each.key} environment."
  assume_role_policy    = data.aws_iam_policy_document.trust[each.key].json
  max_session_duration = 3600
}

data "aws_iam_policy_document" "deployment" {
  for_each = local.environments

  statement {
    sid       = "AllowIdentityCheck"
    effect    = "Allow"
    actions   = ["sts:GetCallerIdentity"]
    resources = ["*"]
  }

  // Thử nghiệm
  # dynamic "statement" {
  #   for_each = each.key == "staging" ? [1] : []
  #   content {
  #     sid       = "SomeStagingOnlyPermission"
  #     effect    = "Allow"
  #     actions   = ["s3:PutObject"]
  #     resources = ["arn:aws:s3:::my-bucket/*"]
  #   }
  # }
}

resource "aws_iam_role_policy" "deployment" {
  for_each = local.environments

  name   = "microservices-devops-${each.key}-deployment-policy"
  role   = aws_iam_role.deployment[each.key].id
  policy = data.aws_iam_policy_document.deployment[each.key].json
}