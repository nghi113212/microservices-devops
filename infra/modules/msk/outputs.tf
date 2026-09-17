output "cluster_arn" {
  description = "ARN of the MSK cluster."
  value       = aws_msk_cluster.main.arn
}

output "cluster_name" {
  description = "Name of the MSK cluster."
  value       = aws_msk_cluster.main.cluster_name
}

output "cluster_uuid" {
  description = "UUID of the MSK cluster."
  value       = aws_msk_cluster.main.cluster_uuid
}

output "bootstrap_brokers_sasl_iam" {
  description = "Bootstrap broker endpoints for SASL/IAM authentication."
  value       = aws_msk_cluster.main.bootstrap_brokers_sasl_iam
}

output "bootstrap_brokers_tls" {
  description = "Bootstrap broker endpoints for TLS authentication."
  value       = aws_msk_cluster.main.bootstrap_brokers_tls
}

output "zookeeper_connect_string_tls" {
  description = "TLS connection string for ZooKeeper."
  value       = aws_msk_cluster.main.zookeeper_connect_string_tls
}