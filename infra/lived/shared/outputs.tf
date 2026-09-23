output "vpc_id" {
  value = module.vpc.vpc_id
}

output "vpc_cidr" {
  value = module.vpc.vpc_cidr
}

output "public_route_table_id" {
  value = module.vpc.public_route_table_id
}

output "private_route_table_id" {
  value = module.vpc.private_route_table_id
}

output "internet_gateway_id" {
  value = module.vpc.internet_gateway_id
}

output "private_subnet_ids" {
  value = module.vpc.private_subnet_ids
}

output "public_subnet_ids" {
  value = module.vpc.public_subnet_ids
}

output "subnet_ids_and_its_az" {
  value = module.vpc.subnet_ids_and_its_az
}

/**
 * ECR Outputs
 */
output "ecr_repository_id" {
  value = module.ecr.repository_id
}

output "ecr_repository_name" {
  value = module.ecr.repository_name
}

output "ecr_repository_url" {
  value = module.ecr.repository_url
}

output "ecr_repository_arn" {
  value = module.ecr.repository_arn
}

/**
 * IAM Role Outputs
 */
output "deployment_role_arns" {
  value = module.github_deployment_iam.deployment_role_arns
}