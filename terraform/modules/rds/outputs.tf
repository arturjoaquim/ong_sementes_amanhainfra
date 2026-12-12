output "db_endpoint" {
  description = "Endpoint de conexao do RDS (host:port)"
  value       = aws_db_instance.postgres.endpoint
}

output "db_address" {
  description = "Host do RDS"
  value       = aws_db_instance.postgres.address
}

output "db_port" {
  description = "Porta do RDS"
  value       = aws_db_instance.postgres.port
}

output "db_name" {
  description = "Nome do banco de dados"
  value       = aws_db_instance.postgres.db_name
}

output "secret_arn" {
  description = "ARN do Secret no Secrets Manager com as credenciais do banco"
  value       = aws_secretsmanager_secret.db_credentials.arn
}


output "db_security_group_id" {
  description = "ID do Security Group do RDS PostgreSQL"
  value       = aws_security_group.db.id
}

output "app_secret_arn" {
  description = "ARN do Secret do usuario DML (ong_app) no Secrets Manager"
  value       = aws_secretsmanager_secret.db_app_credentials.arn
}

output "readonly_secret_arn" {
  description = "ARN do Secret do usuario read-only (ong_readonly) no Secrets Manager"
  value       = aws_secretsmanager_secret.db_readonly_credentials.arn
}
