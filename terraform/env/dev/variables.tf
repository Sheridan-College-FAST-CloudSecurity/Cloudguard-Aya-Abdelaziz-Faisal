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
