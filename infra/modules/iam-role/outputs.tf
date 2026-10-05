output "deployment_role_arns" {
  value = { for k, v in aws_iam_role.deployment : k => v.arn }
}