variable "environment" {
  description = "Environment name"
  type        = string
}

variable "region" {
  description = "AWS region for dashboard metrics"
  type        = string
}

variable "container_log_group_name" {
  description = "Log group the Docker awslogs driver writes to (must match docker_log_group)"
  type        = string
}

variable "retention_in_days" {
  description = "How long container logs are kept"
  type        = number
  default     = 30
}

variable "asg_name" {
  description = "Auto Scaling group name (module.alb_asg.asg_name)"
  type        = string
}

variable "db_identifier" {
  description = "RDS instance identifier (module.rds.db_identifier)"
  type        = string
}

variable "tags" {
  description = "Additional resource tags"
  type        = map(string)
  default     = {}
}
