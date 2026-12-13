output "alb_dns_name" {
  description = "Public URL of the app (http://<this>)"
  value       = aws_lb.main.dns_name
}

output "app_sg_id" {
  description = "App host security group (RDS allows 3306 only from it)"
  value       = aws_security_group.app.id
}

output "asg_name" {
  description = "Auto Scaling group name (used by the image pipeline for instance refresh)"
  value       = aws_autoscaling_group.app.name
}

output "launch_template_id" {
  description = "Launch template ID (the image pipeline writes new digests into it)"
  value       = aws_launch_template.app.id
}
