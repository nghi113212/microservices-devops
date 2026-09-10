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

output "subnet_ids_and_its_az" {
  value = module.vpc.subnet_ids_and_its_az
}