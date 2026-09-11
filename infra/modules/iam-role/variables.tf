variable "oidc_provider_arn" {
  description = "ARN of the OIDC provider for GitHub Actions"
  type        = string
}

variable "github_owner" {
  description = "GitHub owner (user or organization)"
  type        = string
}

variable "github_repo" {
  description = "GitHub repository name"
  type        = string
}