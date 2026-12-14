variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "owner" {
  description = "Owner tag (required by our OPA policy)"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
}

variable "subnets" {
  description = "Public and private subnet CIDRs keyed by Availability Zone"
  type = map(object({
    public_cidr  = string
    private_cidr = string
  }))
}

variable "create_nat_gateway" {
  description = "Create one NAT gateway (costs money while it exists)"
  type        = bool
  default     = true
}

variable "admin_cidrs" {
  description = "Our admin IP addresses (/32) allowed to SSH to the bastion"
  type        = list(string)
}

variable "key_name" {
  description = "EC2 key pair for SSH (AWS Academy vockey)"
  type        = string
  default     = "vockey"
}

variable "repo_url" {
  description = "Git URL the app hosts clone"
  type        = string
}

variable "docker_log_group" {
  description = "CloudWatch log group for container logs (Faisal's CloudWatch module creates it)"
  type        = string
  default     = "/cloudguard/dev/containers"
}

variable "image_refs" {
  description = "Image references by digest (written by the image pipeline)"
  type        = map(string)
}

variable "db_password" {
  description = "RDS master password; set with TF_VAR_db_password, never in a file"
  type        = string
  sensitive   = true
}

variable "api_key" {
  description = "findings-api key; set with TF_VAR_api_key, never in a file"
  type        = string
  sensitive   = true
}
