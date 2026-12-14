output "rds_address" {
  description = "RDS endpoint hostname (goes into the cloudguard/db secret as host)"
  value       = aws_db_instance.database.address
}

output "security_group_id" {
  description = "Security group attached to RDS"
  value       = aws_security_group.database.id
}

output "db_identifier" {
  description = "RDS instance identifier (used by the CloudWatch dashboard)"
  value       = aws_db_instance.database.identifier
}
