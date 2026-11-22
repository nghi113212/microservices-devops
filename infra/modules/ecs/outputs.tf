output "cluster_name" {
  description = "Name of the ECS cluster"
  value       = aws_ecs_cluster.main.name
}

output "service_names" {
  description = "Names of all ECS services"
  value = {
    for service_name, service in aws_ecs_service.this :
    service_name => service.name
  }
}
