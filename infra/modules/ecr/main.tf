resource "aws_ecr_repository" "main" {
  name = var.repository_name

  image_tag_mutability  = "IMMUTABLE"
  force_delete          = var.force_delete

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

}

resource "aws_ecr_lifecycle_policy" "main" {
    repository = aws_ecr_repository.main.name
    
    policy = jsonencode({
        rules = [
            {
                rulePriority = 1
                description  = "Expire untagged images older than ${var.image_retention_days} days"
                selection    = {
                    tagStatus     = "untagged"
                    countType     = "sinceImagePushed"
                    countUnit     = "days"
                    countNumber   = var.image_retention_days
                }
                action       = {
                    type          = "expire"
                }
            },
            
            {
                rulePriority = 2
                description  = "Retain the most recent ${var.max_image_count} image revisions"
                selection = {
                    tagStatus   = "any"
                    countType   = "imageCountMoreThan"
                    countNumber = var.max_image_count
                }
                action = {
                    type = "expire"
                }
            }
            
        ]
    })
}