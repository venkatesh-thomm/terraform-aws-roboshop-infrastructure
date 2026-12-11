locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    Terraform   = "true"
  }
}

data "aws_caller_identity" "current" {}

resource "aws_backup_vault" "infrastructure" {
  name = "${var.project_name}-${var.environment}-infrastructure"

  tags = merge(
    local.common_tags,
    {
      Name = "${var.project_name}-${var.environment}-infrastructure"
    }
  )
}

resource "aws_iam_role" "backup" {
  name = "${var.project_name}-${var.environment}-aws-backup"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "backup.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "backup" {
  role       = aws_iam_role.backup.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
}

resource "aws_backup_plan" "infrastructure" {
  name = "${var.project_name}-${var.environment}-infrastructure"

  rule {
    rule_name                    = "daily"
    target_vault_name            = aws_backup_vault.infrastructure.name
    schedule                     = var.backup_schedule
    schedule_expression_timezone = "Asia/Kolkata"
    start_window                 = 60
    completion_window            = 180

    lifecycle {
      delete_after = var.retention_days
    }
  }

  tags = local.common_tags
}

resource "aws_backup_selection" "infrastructure" {
  name         = "${var.project_name}-${var.environment}-infrastructure"
  iam_role_arn = aws_iam_role.backup.arn
  plan_id      = aws_backup_plan.infrastructure.id

  resources = [
    "arn:aws:ec2:${var.aws_region}:${data.aws_caller_identity.current.account_id}:volume/*",
    "arn:aws:rds:${var.aws_region}:${data.aws_caller_identity.current.account_id}:db:*",
    "arn:aws:rds:${var.aws_region}:${data.aws_caller_identity.current.account_id}:cluster:*",
  ]
}
