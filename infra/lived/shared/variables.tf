variable "aws_region" {
  description = "The AWS region where the VPC will be created"
  type        = string
}

variable "owner" {
  description = "The owner of the resources"
  type        = string
}

variable "vpc_cidr" {
  description = "The CIDR block for the VPC"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block."
  }
}

variable "public_subnet_cidrs" {
  description = "A list of CIDR blocks for the public subnets"
  type        = list(string)

  validation {
    condition     = alltrue([for cidr in var.public_subnet_cidrs : can(cidrnetmask(cidr))])
    error_message = "All public_subnet_cidrs must be valid IPv4 CIDR blocks."
  }
}

variable "private_subnet_cidrs" {
  description = "A list of CIDR blocks for the private subnets"
  type        = list(string)

  validation {
    condition     = alltrue([for cidr in var.private_subnet_cidrs : can(cidrnetmask(cidr))])
    error_message = "All private_subnet_cidrs must be valid IPv4 CIDR blocks."
  }
}

variable "ecr_repository_name" {
  description = "The name of the ECR repository"
  type        = string
}

variable "repo_subject_claim_prefix" {
  description = "The prefix for the subject claim in the OIDC token for GitHub Actions"
  type        = string
}

variable "approved_image_parameter_name" {
  description = "The name of the SSM parameter that stores the approved image digest"
  type        = string
}