data "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"
}

module "github_deployment_iam" {
  source = "../../modules/iam-role"

  oidc_provider_arn    = data.aws_iam_openid_connect_provider.github.arn
  subject_claim_prefix = var.repo_subject_claim_prefix
}