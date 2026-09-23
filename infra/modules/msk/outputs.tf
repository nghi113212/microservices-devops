output "cluster_arn" {
  description = "ARN of the MSK cluster."
  value       = aws_msk_cluster.main.arn
}

output "cluster_name" {
  description = "Name of the MSK cluster."
  value       = aws_msk_cluster.main.cluster_name
}

output "bootstrap_brokers_sasl_iam" {
  description = "Bootstrap broker endpoints for SASL/IAM authentication."
  value       = aws_msk_cluster.main.bootstrap_brokers_sasl_iam
}

output "bootstrap_brokers_tls" {
  description = "Bootstrap broker endpoints for TLS authentication."
  value       = aws_msk_cluster.main.bootstrap_brokers_tls
}

