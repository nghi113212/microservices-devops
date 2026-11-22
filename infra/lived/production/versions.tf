terraform {
  required_version = ">= 1.14.0, < 1.16.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~>6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
  default_tags {
    tags = {
      Owner       = var.owner
      Project     = "microservices-devops"
      ManagedBy   = "terraform"
      Environment = "production"
    }
  }
}