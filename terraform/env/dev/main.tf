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

module "ecr" {
  source      = "../../modules/ecr"
  environment = var.environment

  repository_names = [
    "cloudguard/gateway",
    "cloudguard/findings-api",
    "cloudguard/scanner",
  ]
  tags = local.tags
}

locals {
  db_name     = "cloudguard"
  db_username = "cloudguard"
}

module "rds" {
  source = "../../modules/rds"

  environment        = var.environment
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = values(module.vpc.private_subnets)
  app_sg_id          = module.alb_asg.app_sg_id
  db_name            = local.db_name
  db_username        = local.db_username
  db_password        = var.db_password
  tags               = local.tags
}

module "secrets_manager" {
  source      = "../../modules/secrets_manager"
  environment = var.environment

  db_host     = module.rds.rds_address
  db_username = local.db_username
  db_password = var.db_password
  db_name     = local.db_name
  api_key     = var.api_key
  tags        = local.tags
}

module "cloudwatch" {
  source = "../../modules/cloudwatch"

  environment              = var.environment
  region                   = var.region
  container_log_group_name = var.docker_log_group
  asg_name                 = module.alb_asg.asg_name
  db_identifier            = module.rds.db_identifier
  tags                     = local.tags
}
