variable "oidc_provider_arn" {
  description = "ARN of the OIDC provider for GitHub Actions"
  type        = string
}

variable "subject_claim_prefix" {
  description = "Prefix for the subject claim in the OIDC token"
  type        = string
  default     = "repo"
}

variable "ecr_repository_arn" {
  description = "ARN of the ECR repository for deployment"
  type        = string
}

variable "aws_partition" {
  description = "AWS partition (e.g., aws, aws-cn, aws-us-gov)"
  type        = string
  default     = "aws"
}

variable "aws_region" {
  description = "AWS region for the ECS cluster"
  type        = string
}

variable "aws_account_id" {
  description = "AWS account ID for the ECS cluster"
  type        = string
}

variable "approved_image_parameter_arn" {
  description = "ARN of the SSM parameter for approved image digests"
  type        = string
}