output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnets" {
  value = module.vpc.public_subnets
}

output "private_subnets" {
  value = module.vpc.private_subnets
}

output "nat_gateway_id" {
  value = module.vpc.nat_gateway_id
}

output "bastion_public_ip" {
  value = module.bastion.bastion_public_ip
}

output "bastion_sg_id" {
  value = module.bastion.bastion_sg_id
}

output "alb_dns_name" {
  value = module.alb_asg.alb_dns_name
}

output "app_sg_id" {
  value = module.alb_asg.app_sg_id
}

output "asg_name" {
  value = module.alb_asg.asg_name
}

output "launch_template_id" {
  value = module.alb_asg.launch_template_id
}


output "ecr_repository_urls" {
  description = "ECR repository URLs keyed by name (used by the image pipeline)"
  value       = module.ecr.ecr_repository_urls
}

output "rds_address" {
  description = "RDS endpoint hostname"
  value       = module.rds.rds_address
}

output "db_secret_arn" {
  description = "ARN of the cloudguard/db secret"
  value       = module.secrets_manager.db_secret_arn
}

output "api_key_secret_arn" {
  description = "ARN of the cloudguard/api-key secret"
  value       = module.secrets_manager.api_key_secret_arn
}

output "log_group_names" {
  description = "CloudWatch log groups"
  value       = module.cloudwatch.log_group_names
}
