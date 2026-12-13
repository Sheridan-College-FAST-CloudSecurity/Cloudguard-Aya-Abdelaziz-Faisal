variable "environment" {
  description = "Environment name"
  type        = string
}

variable "region" {
  description = "AWS region"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID (from the vpc module)"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnets for the ALB (2 AZs)"
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "Private subnets for the app hosts (2 AZs)"
  type        = list(string)
}

variable "bastion_sg_id" {
  description = "Bastion security group; the only source allowed to SSH"
  type        = string
}

variable "key_name" {
  description = "EC2 key pair for SSH through the bastion"
  type        = string
}

variable "instance_type" {
  description = "App host instance type"
  type        = string
  default     = "t3.small"
}

variable "root_volume_gb" {
  description = "Root disk size in GB"
  type        = number
  default     = 20
}

variable "instance_profile_name" {
  description = "Existing instance profile (AWS Academy: LabInstanceProfile)"
  type        = string
  default     = "LabInstanceProfile"
}

variable "min_size" {
  description = "ASG minimum size"
  type        = number
  default     = 1
}

variable "desired_capacity" {
  description = "ASG desired size (dev keeps 1 so scans are not duplicated)"
  type        = number
  default     = 1
}

variable "max_size" {
  description = "ASG maximum size"
  type        = number
  default     = 2

  validation {
    condition     = var.max_size >= 1 && var.max_size <= 4
    error_message = "max_size must be between 1 and 4."
  }
}

variable "app_port" {
  description = "Gateway port on the host"
  type        = number
  default     = 8080
}

variable "health_check_path" {
  description = "ALB health check path on the gateway"
  type        = string
  default     = "/api/health"
}

variable "repo_url" {
  description = "Git URL the hosts clone (compose file, seccomp profiles, host scripts)"
  type        = string
}

variable "repo_branch" {
  description = "Branch the hosts clone"
  type        = string
  default     = "main"
}

variable "compose_file" {
  description = "Production compose file, relative to the repo root"
  type        = string
  default     = "host/docker-compose.prod.yml"
}

variable "docker_log_group" {
  description = "CloudWatch log group for the awslogs driver (created in Terraform)"
  type        = string
}

variable "image_refs" {
  description = "Image references by digest for gateway, findings-api and scanner"
  type        = map(string)

  validation {
    condition     = alltrue([for k in ["gateway", "findings-api", "scanner"] : contains(keys(var.image_refs), k)])
    error_message = "image_refs needs the keys gateway, findings-api and scanner."
  }
}

variable "tags" {
  description = "Additional tags"
  type        = map(string)
  default     = {}
}
