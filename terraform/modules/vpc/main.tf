# VPC module (based on Week 10 Lab 3: modules, multi-AZ)
# 2 AZs, public + private subnets, one NAT gateway for private egress.

locals {
  common_tags = merge(var.tags, {
    Environment = var.environment
    ManagedBy   = "Terraform"
  })
}

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(local.common_tags, {
    Name = "${var.environment}-cloudguard-vpc"
  })
}

# Default security group with no rules = denies all traffic
# (Checkov CKV2_AWS_12, fixed the same way in the Nov 26 class scan)
resource "aws_default_security_group" "default" {
  vpc_id = aws_vpc.main.id

  tags = merge(local.common_tags, {
    Name = "${var.environment}-default-sg-deny-all"
  })
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = merge(local.common_tags, {
    Name = "${var.environment}-igw"
  })
}

# Public subnets: ALB, bastion and NAT gateway only.
# No public IP by default (Checkov CKV_AWS_130); the bastion asks for one itself.
resource "aws_subnet" "public" {
  for_each = var.subnets

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value.public_cidr
  availability_zone       = each.key
  map_public_ip_on_launch = false

  tags = merge(local.common_tags, {
    Name = "${var.environment}-public-${each.key}"
    Tier = "public"
  })
}

# Private subnets: ASG instances and RDS
resource "aws_subnet" "private" {
  for_each = var.subnets

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value.private_cidr
  availability_zone       = each.key
  map_public_ip_on_launch = false

  tags = merge(local.common_tags, {
    Name = "${var.environment}-private-${each.key}"
    Tier = "private"
  })
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = merge(local.common_tags, {
    Name = "${var.environment}-public-rt"
  })
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}

resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  tags = merge(local.common_tags, {
    Name = "${var.environment}-private-rt"
  })
}

resource "aws_eip" "nat" {
  count  = var.create_nat_gateway ? 1 : 0
  domain = "vpc"

  tags = merge(local.common_tags, {
    Name = "${var.environment}-nat-eip"
  })
}

resource "aws_nat_gateway" "main" {
  count = var.create_nat_gateway ? 1 : 0

  allocation_id = aws_eip.nat[0].id
  subnet_id     = aws_subnet.public[sort(keys(var.subnets))[0]].id

  tags = merge(local.common_tags, {
    Name = "${var.environment}-nat"
  })

  depends_on = [aws_internet_gateway.main]
}

resource "aws_route" "private_nat" {
  count = var.create_nat_gateway ? 1 : 0

  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.main[0].id
}

resource "aws_route_table_association" "private" {
  for_each = aws_subnet.private

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private.id
}

# ---------------------------------------------------------------
# VPC flow logs to an S3 bucket
# (same approach as the Nov 26 class: S3 instead of CloudWatch because of cost;
#  the S3 bucket is then hardened until tfsec and Checkov are clean)
# ---------------------------------------------------------------

# The bucket itself is created by hand in the console (like the state bucket in Week 12 Lab 1).
# AWS Academy denies s3:GetBucketObjectLockConfiguration (explicit deny in the SCP), and the
# AWS provider reads that setting for every aws_s3_bucket, so Terraform cannot manage the bucket.
# Terraform still hardens it and sends the flow logs to it.
locals {
  flow_logs_bucket_arn = "arn:aws:s3:::${var.flow_logs_bucket_name}"
}

resource "aws_s3_bucket_public_access_block" "flow_logs" {
  bucket = var.flow_logs_bucket_name

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "flow_logs" {
  bucket = var.flow_logs_bucket_name

  versioning_configuration {
    status = "Enabled"
  }
}

#tfsec:ignore:aws-s3-encryption-customer-key
resource "aws_s3_bucket_server_side_encryption_configuration" "flow_logs" {
  bucket = var.flow_logs_bucket_name

  rule {
    apply_server_side_encryption_by_default {
      # SSE-S3: S3 log delivery does not work with the AWS-managed KMS key
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "flow_logs" {
  bucket = var.flow_logs_bucket_name

  rule {
    id     = "expire-flow-logs"
    status = "Enabled"

    filter {}

    expiration {
      days = var.flow_logs_retention_days
    }

    noncurrent_version_expiration {
      noncurrent_days = var.flow_logs_retention_days
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 1
    }
  }
}

resource "aws_flow_log" "main" {
  vpc_id               = aws_vpc.main.id
  log_destination      = local.flow_logs_bucket_arn
  log_destination_type = "s3"
  traffic_type         = "ALL"

  tags = merge(local.common_tags, {
    Name = "${var.environment}-vpc-flow-log"
  })
}
