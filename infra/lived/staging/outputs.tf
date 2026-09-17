output "msk_cluster_arn" {
  description = "ARN of the staging MSK cluster."
  value       = module.staging.cluster_arn
}

output "msk_cluster_name" {
  description = "Name of the staging MSK cluster."
  value       = module.staging.cluster_name
}

output "msk_bootstrap_brokers_sasl_iam" {
  description = "Bootstrap brokers for connecting to staging MSK using SASL/IAM."
  value       = module.staging.bootstrap_brokers_sasl_iam
}

output "ecs_security_group_id" {
  description = "Security group ID for staging ECS tasks."
  value       = module.staging-sg.ecs_security_group_id
}

output "msk_security_group_id" {
  description = "Security group ID for staging MSK."
  value       = module.staging-sg.msk_security_group_id
}

