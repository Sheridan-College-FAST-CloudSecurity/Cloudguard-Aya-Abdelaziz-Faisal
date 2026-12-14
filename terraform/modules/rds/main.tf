locals {
  common_tags = merge(var.tags, {
    Environment = var.environment
    ManagedBy   = "Terraform"
  })
}

# No egress block: Terraform removes the default allow-all egress rule,
# and the database never starts outbound connections.
resource "aws_security_group" "database" {
  name_prefix = "${var.environment}-rds-"
  description = "MySQL access for the ${var.environment} CloudGuard database"
  vpc_id      = var.vpc_id

  ingress {
    description     = "MySQL from the app hosts only"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [var.app_sg_id]
  }

  tags = merge(local.common_tags, {
    Name = "${var.environment}-rds-sg"
  })
}

resource "aws_db_subnet_group" "database" {
  name        = "${var.environment}-cloudguard-rds-subnets"
  description = "Private subnets for the ${var.environment} CloudGuard database"
  subnet_ids  = var.private_subnet_ids

  tags = merge(local.common_tags, {
    Name = "${var.environment}-cloudguard-rds-subnets"
  })
}

#tfsec:ignore:AVD-AWS-0176
#tfsec:ignore:aws-rds-enable-performance-insights
resource "aws_db_instance" "database" {
  #checkov:skip=CKV_AWS_118:Enhanced monitoring needs an IAM role; AWS Academy does not allow creating IAM roles
  #checkov:skip=CKV_AWS_161:findings-api authenticates with username and password from the cloudguard/db secret
  #checkov:skip=CKV_AWS_157:Single-AZ to limit lab cost (same as Week 10 Lab 4 dev)
  #checkov:skip=CKV_AWS_293:Lab database must be destroyable (same as Week 10 Lab 4)
  identifier     = "${var.environment}-cloudguard-db"
  engine         = "mysql"
  engine_version = "8.0"
  instance_class = var.instance_class

  db_name  = var.db_name
  username = var.db_username
  password = var.db_password
  port     = 3306

  allocated_storage       = 20
  storage_type            = "gp3"
  storage_encrypted       = true
  backup_retention_period = var.backup_retention_period

  db_subnet_group_name   = aws_db_subnet_group.database.name
  vpc_security_group_ids = [aws_security_group.database.id]
  publicly_accessible    = false
  multi_az               = false

  # Disposable lab defaults (same as Week 10 Lab 4)
  #tfsec:ignore:AVD-AWS-0177  
  deletion_protection = false
  skip_final_snapshot = true

  auto_minor_version_upgrade = true
  copy_tags_to_snapshot      = true

  # Send MySQL error and slow query logs to CloudWatch Logs
  enabled_cloudwatch_logs_exports = ["error", "slowquery"]

  tags = merge(local.common_tags, {
    Name = "${var.environment}-cloudguard-db"
  })
}
