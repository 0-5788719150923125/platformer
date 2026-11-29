output "replicated_secret_arns" {
  description = "Map of replicated secret name to local ARN"
  # From the versions, not the secrets: whoever uses an ARN (e.g. a host that
  # reads the value at deploy time) is ordered after the value exists.
  value = { for k, v in aws_secretsmanager_secret_version.replicated : k => v.secret_arn }
}

output "replicated_parameter_arns" {
  description = "Map of replicated parameter name to ARN"
  value       = { for k, v in aws_ssm_parameter.replicated : k => v.arn }
}

output "replicated_parameter_names" {
  description = "Map of secret key to SSM parameter name"
  value       = { for k, v in aws_ssm_parameter.replicated : k => v.name }
}
