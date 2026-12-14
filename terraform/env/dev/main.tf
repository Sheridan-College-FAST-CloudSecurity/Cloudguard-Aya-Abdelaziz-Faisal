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
  flow_logs_bucket_name = "cloudguard-flowlogs-${var.environment}-aya-1269"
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

module "alb_asg" {
  source = "../../modules/alb_asg"

  environment        = var.environment
  region             = var.region
  vpc_id             = module.vpc.vpc_id
  vpc_cidr           = var.vpc_cidr
  public_subnet_ids  = values(module.vpc.public_subnets)
  private_subnet_ids = values(module.vpc.private_subnets)
  bastion_sg_id      = module.bastion.bastion_sg_id
  key_name           = var.key_name
  repo_url           = var.repo_url
  docker_log_group   = var.docker_log_group
  image_refs         = var.image_refs
  tags               = local.tags
}

# DEMO ONLY (blocked PR): opens SSH on the app hosts to the whole internet.
# tfsec, Checkov and OPA must stop this pull request. Never merge it.
resource "aws_vpc_security_group_ingress_rule" "demo_ssh_open" {
  security_group_id = module.alb_asg.app_sg_id
  description       = "DEMO: SSH open to the world"
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = "0.0.0.0/0"

  tags = merge(local.tags, { Environment = var.environment })
}
