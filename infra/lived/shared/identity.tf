data "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"
}

data "aws_partition" "current" {}

data "aws_caller_identity" "current" {}

module "github_deployment_iam" {
  source = "../../modules/iam-role"

  ecr_repository_arn           = module.ecr.repository_arn
  aws_partition                = data.aws_partition.current.partition
  aws_region                   = var.aws_region
  aws_account_id               = data.aws_caller_identity.current.account_id
  oidc_provider_arn            = data.aws_iam_openid_connect_provider.github.arn
  subject_claim_prefix         = var.repo_subject_claim_prefix
  approved_image_parameter_arn = aws_ssm_parameter.approved_image_digest.arn
}