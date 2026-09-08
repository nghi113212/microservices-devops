variable "aws_region" {
  description = "The AWS region to deploy resources in"
  type        = string
  default     = "ap-southeast-1"
}

variable "owner" {
  description = "The owner of the resources"
  type        = string
}

variable "terraform_state_bucket_name" {
  description = "The name of the S3 bucket to store Terraform state"
  type        = string

  validation {
    condition     = length(var.terraform_state_bucket_name) >= 3 && length(var.terraform_state_bucket_name) <= 63
    error_message = "terraform_state_bucket_name must contain between 3 and 63 characters."
  }
}

variable "force_destroy" {
  description = "Whether to force destroy the S3 bucket when deleting"
  type        = bool
  default     = false
}