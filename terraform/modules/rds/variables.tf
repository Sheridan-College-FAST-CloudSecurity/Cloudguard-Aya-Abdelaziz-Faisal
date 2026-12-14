variable "environment" {
  description = "Environment label used in resource names and tags"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID from module.vpc"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs spanning at least two Availability Zones"
  type        = list(string)

  validation {
    condition     = length(var.private_subnet_ids) >= 2
    error_message = "Provide at least two private subnet IDs in distinct Availability Zones."
  }
}

variable "app_sg_id" {
  description = "App host security group; the only source allowed to reach MySQL"
  type        = string
}

variable "instance_class" {
  description = "RDS DB instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "backup_retention_period" {
  description = "Automated backup retention in days"
  type        = number
  default     = 7
}

variable "db_name" {
  description = "Initial database name"
  type        = string
  default     = "cloudguard"
}

variable "db_username" {
  description = "RDS master username"
  type        = string
  default     = "cloudguard"
}

variable "db_password" {
  description = "RDS master password; supply with TF_VAR_db_password, never in a file"
  type        = string
  sensitive   = true
}

variable "tags" {
  description = "Additional resource tags"
  type        = map(string)
  default     = {}
}
