output "terraform_state_bucket_name" {
  description = "Name of the state bucket"
  value       = aws_s3_bucket.terraform_state_bucket.id
}

output "terraform_state_bucket_arn" {
  description = "ARN of the state bucket"
  value       = aws_s3_bucket.terraform_state_bucket.arn
}

output "terraform_state_bucket_region" {
  description = "Region of the state bucket"
  value       = var.aws_region
}