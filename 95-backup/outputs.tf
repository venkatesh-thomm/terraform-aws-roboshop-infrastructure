output "backup_vault_name" {
  description = "Name of the AWS Backup vault containing infrastructure recovery points"
  value       = aws_backup_vault.infrastructure.name
}

output "backup_plan_id" {
  description = "ID of the infrastructure AWS Backup plan"
  value       = aws_backup_plan.infrastructure.id
}
