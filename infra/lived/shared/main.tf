data "aws_availability_zones" "available" {
  state = "available"
}

module "vpc" {
  source = "../../modules/vpc"

  vpc_name             = "microservices-devops-vpc"
  vpc_cidr             = var.vpc_cidr
  availability_zones   = slice(data.aws_availability_zones.available.names, 0, 2)
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs

}

module "ecr" {
  source = "../../modules/ecr"

  repository_name      = var.ecr_repository_name
  image_retention_days = 14
  max_image_count      = 14
  force_delete         = false
}