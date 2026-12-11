variable "project_name" {
  type    = string
  default = "roboshop"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "aws_region" {
  type        = string
  description = "AWS region containing the EBS volumes and RDS databases"
  default     = "us-east-1"
}

variable "backup_schedule" {
  type        = string
  description = "AWS Backup cron schedule in Asia/Kolkata"
  default     = "cron(0 3 * * ? *)"
}

variable "retention_days" {
  type        = number
  description = "Number of days to retain each backup recovery point"
  default     = 30

  validation {
    condition     = var.retention_days > 0
    error_message = "retention_days must be greater than zero."
  }
}
