output "msk_cluster_arn" {
  description = "ARN of the production MSK cluster."
  value       = module.msk.cluster_arn
}

output "msk_cluster_name" {
  description = "Name of the production MSK cluster."
  value       = module.msk.cluster_name
}

output "msk_bootstrap_brokers_sasl_iam" {
  description = "Bootstrap brokers for connecting to production MSK using SASL/IAM."
  value       = module.msk.bootstrap_brokers_sasl_iam
}

output "ecs_security_group_id" {
  description = "Security group ID for production ECS tasks."
  value       = module.production-sg.ecs_security_group_id
}

output "msk_security_group_id" {
  description = "Security group ID for production MSK."
  value       = module.production-sg.msk_security_group_id
}

