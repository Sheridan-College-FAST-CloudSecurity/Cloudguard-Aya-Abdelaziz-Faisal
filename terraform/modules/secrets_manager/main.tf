locals {
  common_tags = merge(var.tags, {
    Environment = var.environment
    ManagedBy   = "Terraform"
  })
}
# Names must match host/fetch-secrets.sh
#tfsec:ignore:aws-ssm-secret-use-customer-key
resource "aws_secretsmanager_secret" "db" {
  #checkov:skip=CKV_AWS_149:AWS-managed key, same decision as state, lock table and ECR
  #checkov:skip=CKV2_AWS_57:Rotation needs a Lambda function and IAM role; not possible in AWS Academy

  name                    = "cloudguard/db"
  description             = "CloudGuard database connection for findings-api"
  recovery_window_in_days = var.recovery_window_in_days

  tags = local.common_tags
}

resource "aws_secretsmanager_secret_version" "db" {
  secret_id = aws_secretsmanager_secret.db.id
  secret_string = jsonencode({
    host     = var.db_host
    username = var.db_username
    password = var.db_password
    dbname   = var.db_name
  })
}

#tfsec:ignore:aws-ssm-secret-use-customer-key
resource "aws_secretsmanager_secret" "api_key" {
  #checkov:skip=CKV_AWS_149:AWS-managed key, same decision as state, lock table and ECR
  #checkov:skip=CKV2_AWS_57:Rotation needs a Lambda function and IAM role; not possible in AWS Academy

  name                    = "cloudguard/api-key"
  description             = "API key that scanner uses to post findings"
  recovery_window_in_days = var.recovery_window_in_days

  tags = local.common_tags
}

resource "aws_secretsmanager_secret_version" "api_key" {
  secret_id     = aws_secretsmanager_secret.api_key.id
  secret_string = var.api_key
}
