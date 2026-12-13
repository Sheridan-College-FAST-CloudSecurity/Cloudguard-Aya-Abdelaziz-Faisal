terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

locals {
  tags = {
    Project = "CloudGuard"
    Owner   = var.owner
  }
}

module "vpc" {
  source = "../../modules/vpc"

  environment           = var.environment
  vpc_cidr              = var.vpc_cidr
  subnets               = var.subnets
  create_nat_gateway    = var.create_nat_gateway
  flow_logs_bucket_name = "cloudguard-flowlogs-${var.environment}-1269"
  tags                  = local.tags
}

module "bastion" {
  source = "../../modules/bastion"

  environment      = var.environment
  vpc_id           = module.vpc.vpc_id
  vpc_cidr         = var.vpc_cidr
  public_subnet_id = module.vpc.public_subnets[sort(keys(var.subnets))[0]]
  admin_cidrs      = var.admin_cidrs
  key_name         = var.key_name
  tags             = local.tags
}
