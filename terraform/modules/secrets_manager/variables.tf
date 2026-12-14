variable "environment" {
  description = "Environment name used in tags (required by the OPA policy)"
  type        = string
}

variable "db_host" {
  description = "RDS hostname (module.rds.rds_address)"
  type        = string
}

variable "db_username" {
  description = "Database username"
  type        = string
}

variable "db_password" {
  description = "Database password; supply with TF_VAR_db_password"
  type        = string
  sensitive   = true
}

variable "db_name" {
  description = "Database name"
  type        = string
}

variable "api_key" {
  description = "findings-api key; supply with TF_VAR_api_key"
  type        = string
  sensitive   = true
}

variable "recovery_window_in_days" {
  description = "Days before a deleted secret is gone; 0 lets the lab destroy and recreate the same names"
  type        = number
  default     = 0
}

variable "tags" {
  description = "Additional resource tags"
  type        = map(string)
  default     = {}
}
