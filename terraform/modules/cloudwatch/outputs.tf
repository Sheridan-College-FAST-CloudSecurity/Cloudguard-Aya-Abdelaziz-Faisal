output "log_group_names" {
  description = "CloudWatch log groups created for CloudGuard"
  value       = [aws_cloudwatch_log_group.containers.name]
}

output "dashboard_name" {
  description = "CloudWatch dashboard name"
  value       = aws_cloudwatch_dashboard.main.dashboard_name
}
