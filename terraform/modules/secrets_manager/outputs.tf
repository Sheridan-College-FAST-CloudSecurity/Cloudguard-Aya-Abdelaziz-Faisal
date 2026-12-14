output "db_secret_arn" {
  description = "ARN of the cloudguard/db secret"
  value       = aws_secretsmanager_secret.db.arn
}

output "api_key_secret_arn" {
  description = "ARN of the cloudguard/api-key secret"
  value       = aws_secretsmanager_secret.api_key.arn
}
