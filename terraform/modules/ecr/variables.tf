variable "environment" {
  description = "Environment name used in tags (required by the OPA policy)"
  type        = string
}

variable "repository_names" {
  description = "ECR repositories to create, one per service image"
  type        = list(string)
}

variable "tags" {
  description = "Additional tags applied to resources"
  type        = map(string)
  default     = {}
}
