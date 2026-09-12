variable "oidc_provider_arn" {
  description = "ARN of the OIDC provider for GitHub Actions"
  type        = string
}

variable "subject_claim_prefix" {
  description = "Prefix for the subject claim in the OIDC token"
  type        = string
  default     = "repo"
}