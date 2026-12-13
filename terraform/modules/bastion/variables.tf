variable "environment" {
  description = "Environment name"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID (from the vpc module)"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR; the bastion may SSH only inside it"
  type        = string
}

variable "public_subnet_id" {
  description = "Public subnet for the bastion"
  type        = string
}

variable "admin_cidrs" {
  description = "Admin IP addresses allowed to SSH, each as /32"
  type        = list(string)

  validation {
    condition     = length(var.admin_cidrs) > 0 && alltrue([for c in var.admin_cidrs : endswith(c, "/32")])
    error_message = "Give at least one admin IP, and every entry must be a single address ending in /32."
  }
}

variable "key_name" {
  description = "Existing EC2 key pair for key-based SSH login"
  type        = string
}

variable "instance_type" {
  description = "Bastion instance type"
  type        = string
  default     = "t3.micro"
}

variable "tags" {
  description = "Additional tags"
  type        = map(string)
  default     = {}
}
