# Bastion host (based on Quiz 4 web_server module + Week 10 Lab 3 modules)
# The only admin path to the private hosts: SSH from our IPs, key-based login.

# Ubuntu LTS (24.04) from Canonical, same OS as the app hosts
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

locals {
  common_tags = merge(var.tags, {
    Environment = var.environment
    ManagedBy   = "Terraform"
  })
}

resource "aws_security_group" "bastion" {
  name        = "${var.environment}-bastion-sg"
  description = "Bastion: SSH only from admin IPs"
  vpc_id      = var.vpc_id

  tags = merge(local.common_tags, {
    Name = "${var.environment}-bastion-sg"
  })
}

# Inbound SSH only from our own /32 addresses (loop over the list)
resource "aws_vpc_security_group_ingress_rule" "ssh_admin" {
  for_each = toset(var.admin_cidrs)

  security_group_id = aws_security_group.bastion.id
  description       = "SSH from admin IP"
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = each.value

  tags = local.common_tags
}

# Outbound SSH only inside the VPC (to reach the private hosts)
resource "aws_vpc_security_group_egress_rule" "ssh_vpc" {
  security_group_id = aws_security_group.bastion.id
  description       = "SSH to private hosts in the VPC"
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = var.vpc_cidr

  tags = local.common_tags
}

# Outbound HTTPS for package updates (apt)
resource "aws_vpc_security_group_egress_rule" "https" {
  security_group_id = aws_security_group.bastion.id
  description       = "HTTPS for package updates"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = "0.0.0.0/0"

  tags = local.common_tags
}

resource "aws_instance" "bastion" {
  #checkov:skip=CKV2_AWS_41:The bastion needs no AWS API access, so no instance profile (least privilege)
  #checkov:skip=CKV_AWS_88:A bastion must have a public IP; SSH is limited to our /32 addresses

  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = var.public_subnet_id
  vpc_security_group_ids      = [aws_security_group.bastion.id]
  key_name                    = var.key_name
  associate_public_ip_address = true
  monitoring                  = true
  ebs_optimized               = true

  # IMDSv2 only. Hop limit 1: no containers run on the bastion.
  metadata_options {
    http_tokens                 = "required"
    http_endpoint               = "enabled"
    http_put_response_hop_limit = 1
  }

  root_block_device {
    encrypted = true
  }

  tags = merge(local.common_tags, {
    Name = "${var.environment}-bastion"
  })
}
