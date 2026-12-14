# ALB + Auto Scaling group + launch template (Ubuntu LTS)
# Based on: Quiz 4 (EC2 module, IMDSv2, encrypted disk), Week 10 Lab 3 (modules),
# containerization Assignment 4 (launch template user_data, daemon.json, Compose as a systemd unit).

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

locals {
  name = "${var.environment}-cloudguard"

  common_tags = merge(var.tags, {
    Environment = var.environment
    ManagedBy   = "Terraform"
  })
}

# ---------------- Security groups ----------------

# ALB: the only public entry point (HTTP 80 from the internet)
resource "aws_security_group" "alb" {
  name        = "${local.name}-alb-sg"
  description = "ALB: HTTP from the internet, forwards to the app hosts"
  vpc_id      = var.vpc_id

  tags = merge(local.common_tags, { Name = "${local.name}-alb-sg" })
}

#tfsec:ignore:aws-ec2-no-public-ingress-sgr
resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  #checkov:skip=CKV_AWS_260:The ALB is the only public entry point, so HTTP 80 from the internet is required

  security_group_id = aws_security_group.alb.id
  description       = "HTTP from the internet (public entry point)"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"

  tags = local.common_tags
}

resource "aws_vpc_security_group_egress_rule" "alb_to_app" {
  security_group_id = aws_security_group.alb.id
  description       = "To the gateway port on the app hosts"
  ip_protocol       = "tcp"
  from_port         = var.app_port
  to_port           = var.app_port
  cidr_ipv4         = var.vpc_cidr

  tags = local.common_tags
}

# App hosts: gateway port only from the ALB, SSH only from the bastion
resource "aws_security_group" "app" {
  name        = "${local.name}-app-sg"
  description = "App hosts: gateway port from ALB, SSH from bastion"
  vpc_id      = var.vpc_id

  tags = merge(local.common_tags, { Name = "${local.name}-app-sg" })
}

resource "aws_vpc_security_group_ingress_rule" "app_from_alb" {
  security_group_id            = aws_security_group.app.id
  description                  = "Gateway port from the ALB only"
  ip_protocol                  = "tcp"
  from_port                    = var.app_port
  to_port                      = var.app_port
  referenced_security_group_id = aws_security_group.alb.id

  tags = local.common_tags
}

resource "aws_vpc_security_group_ingress_rule" "app_ssh_from_bastion" {
  #checkov:skip=CKV_AWS_24:False positive: the source is the bastion security group, not 0.0.0.0/0

  security_group_id            = aws_security_group.app.id
  description                  = "SSH from the bastion only"
  ip_protocol                  = "tcp"
  from_port                    = 22
  to_port                      = 22
  referenced_security_group_id = var.bastion_sg_id

  tags = local.common_tags
}

# Outbound: HTTPS (ECR, Secrets Manager, AWS APIs for the scanner, GitHub),
# HTTP (apt packages) through the NAT gateway, and MySQL to RDS inside the VPC
#tfsec:ignore:aws-ec2-no-public-egress-sgr
resource "aws_vpc_security_group_egress_rule" "app_https" {
  security_group_id = aws_security_group.app.id
  description       = "HTTPS to AWS APIs, ECR and GitHub"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = "0.0.0.0/0"

  tags = local.common_tags
}

#tfsec:ignore:aws-ec2-no-public-egress-sgr
resource "aws_vpc_security_group_egress_rule" "app_http" {
  security_group_id = aws_security_group.app.id
  description       = "HTTP for apt package mirrors"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"

  tags = local.common_tags
}

resource "aws_vpc_security_group_egress_rule" "app_mysql" {
  security_group_id = aws_security_group.app.id
  description       = "MySQL to RDS inside the VPC"
  ip_protocol       = "tcp"
  from_port         = 3306
  to_port           = 3306
  cidr_ipv4         = var.vpc_cidr

  tags = local.common_tags
}

# ---------------- Application Load Balancer ----------------

#tfsec:ignore:aws-elb-alb-not-public
resource "aws_lb" "main" {
  #checkov:skip=CKV_AWS_91:Access logs need an extra bucket with an ELB bucket policy; VPC flow logs already record traffic
  #checkov:skip=CKV_AWS_150:Deletion protection is off so the lab can be destroyed to save budget
  #checkov:skip=CKV2_AWS_28:WAF is out of scope and budget for the lab
  #checkov:skip=CKV2_AWS_20:No HTTPS: AWS Academy has no domain or ACM certificate

  name                       = "${local.name}-alb"
  internal                   = false
  load_balancer_type         = "application"
  security_groups            = [aws_security_group.alb.id]
  subnets                    = var.public_subnet_ids
  drop_invalid_header_fields = true

  tags = merge(local.common_tags, { Name = "${local.name}-alb" })
}

resource "aws_lb_target_group" "app" {
  #checkov:skip=CKV_AWS_378:Traffic from the ALB to the gateway stays inside the VPC on HTTP

  name     = "${local.name}-tg"
  port     = var.app_port
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path                = var.health_check_path
    matcher             = "200"
    interval            = 30
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = merge(local.common_tags, { Name = "${local.name}-tg" })
}

#tfsec:ignore:aws-elb-http-not-used
resource "aws_lb_listener" "http" {
  #checkov:skip=CKV_AWS_2:No HTTPS: AWS Academy has no domain or ACM certificate
  #checkov:skip=CKV_AWS_103:No HTTPS listener, so no TLS policy

  load_balancer_arn = aws_lb.main.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }

  tags = local.common_tags
}

# ---------------- Launch template ----------------

resource "aws_launch_template" "app" {
  #checkov:skip=CKV_AWS_341:Hop limit 2 is required so the scanner container can reach IMDS; the host firewall allows only the scanner

  name_prefix            = "${local.name}-"
  image_id               = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.app.id]
  update_default_version = true

  # LabInstanceProfile (AWS Academy: we may not create IAM)
  iam_instance_profile {
    name = var.instance_profile_name
  }

  # IMDSv2 only, hop limit 2 so containers can reach it (spec)
  metadata_options {
    http_tokens                 = "required"
    http_endpoint               = "enabled"
    http_put_response_hop_limit = 2
  }

  monitoring {
    enabled = true
  }

  block_device_mappings {
    device_name = "/dev/sda1"

    ebs {
      volume_size           = var.root_volume_gb
      volume_type           = "gp3"
      encrypted             = true
      delete_on_termination = true
    }
  }

  user_data = base64encode(templatefile("${path.module}/user_data.sh.tftpl", {
    region             = var.region
    vpc_cidr           = var.vpc_cidr
    repo_url           = var.repo_url
    repo_branch        = var.repo_branch
    compose_file       = var.compose_file
    log_group          = var.docker_log_group
    gateway_image      = var.image_refs["gateway"]
    findings_api_image = var.image_refs["findings-api"]
    scanner_image      = var.image_refs["scanner"]
  }))

  tag_specifications {
    resource_type = "instance"
    tags          = merge(local.common_tags, { Name = "${local.name}-app" })
  }

  tag_specifications {
    resource_type = "volume"
    tags          = merge(local.common_tags, { Name = "${local.name}-app" })
  }

  tags = merge(local.common_tags, { Name = "${local.name}-lt" })

  # The image pipeline (T3) owns the image digests: it writes a new launch template
  # version with the new GATEWAY_IMAGE, FINDINGS_API_IMAGE and SCANNER_IMAGE lines and
  # starts an instance refresh. Without this, the next terraform apply would put the
  # old digests from image_refs back. Trade-off: a change to user_data.sh.tftpl is not
  # applied by Terraform any more (see the security decision log).
  lifecycle {
    ignore_changes = [user_data]
  }
}

# ---------------- Auto Scaling group ----------------

resource "aws_autoscaling_group" "app" {
  name                      = "${local.name}-asg"
  min_size                  = var.min_size
  desired_capacity          = var.desired_capacity
  max_size                  = var.max_size
  vpc_zone_identifier       = var.private_subnet_ids
  target_group_arns         = [aws_lb_target_group.app.arn]
  health_check_type         = "ELB"
  health_check_grace_period = 600

  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"
  }

  # A new launch template version replaces the instance (rolling)
  instance_refresh {
    strategy = "Rolling"

    preferences {
      min_healthy_percentage = 0
    }
  }

  dynamic "tag" {
    for_each = merge(local.common_tags, { Name = "${local.name}-app" })

    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    }
  }
}
