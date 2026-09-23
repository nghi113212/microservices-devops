output "repository_name" {
  description = "Name of ECR repository"
  value       = aws_ecr_repository.main.name
}

output "repository_url" {
  description = "URL of ECR repository"
  value       = aws_ecr_repository.main.repository_url
}

output "repository_id" {
  description = "Repository's Id"
  value       = aws_ecr_repository.main.id
}

output "repository_arn" {
  description = "ARN of ECR repository"
  value       = aws_ecr_repository.main.arn
}