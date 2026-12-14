variable "environment" {
  description = "Environment name used in resource names and tags"
  type        = string

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment must be dev or prod."
  }
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC"
  type        = string
}

variable "subnets" {
  description = "Public and private subnet CIDRs keyed by Availability Zone"
  type = map(object({
    public_cidr  = string
    private_cidr = string
  }))

  validation {
    condition     = length(var.subnets) >= 2
    error_message = "Provide subnet definitions for at least two Availability Zones."
  }
}

variable "create_nat_gateway" {
  description = "Whether to create one NAT gateway for private subnet egress"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Additional tags applied to resources"
  type        = map(string)
  default     = {}
}

variable "flow_logs_bucket_name" {
  description = "Existing S3 bucket for VPC flow logs (created by hand in the console)"
  type        = string
}

variable "flow_logs_retention_days" {
  description = "Days to keep flow log objects"
  type        = number
  default     = 30
}
