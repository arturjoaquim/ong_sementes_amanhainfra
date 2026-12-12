resource "random_password" "master_password" {
  length           = 24
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

resource "aws_secretsmanager_secret" "db_credentials" {
  name                    = "${var.project_name}-${var.environment}-db-credentials"
  description             = "Credenciais de acesso ao PostgreSQL RDS"
  recovery_window_in_days = 0

  tags = {
    Name        = "${var.project_name}-${var.environment}-db-secret"
    Environment = var.environment
  }
}

resource "aws_secretsmanager_secret_version" "db_credentials" {
  secret_id = aws_secretsmanager_secret.db_credentials.id
  secret_string = jsonencode({
    engine   = "postgres"
    host     = aws_db_instance.postgres.address
    port     = aws_db_instance.postgres.port
    username = var.db_username
    password = random_password.master_password.result
    dbname   = var.db_name
  })
}

# -------------------------------------------------------------------------
# SECRETS DE MENOR PRIVILEGIO (SPRING BOOT DML & READ-ONLY)
# -------------------------------------------------------------------------
resource "random_password" "db_app_password" {
  length           = 24
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

#trivy:ignore:AVD-AWS-0098 Chave KMS gerenciada pela AWS (aws/secretsmanager) utilizada por otimizacao de custos da ONG ($0 vs $1/mes por CMK).
resource "aws_secretsmanager_secret" "db_app_credentials" {
  name                    = "${var.project_name}-${var.environment}-db-app-credentials"
  description             = "Credenciais do usuario DML (ong_app) usado pelo Spring Boot"
  recovery_window_in_days = 7
}

resource "aws_secretsmanager_secret_version" "db_app_credentials" {
  secret_id = aws_secretsmanager_secret.db_app_credentials.id
  secret_string = jsonencode({
    username = "ong_app"
    password = random_password.db_app_password.result
    dbname   = var.db_name
    host     = aws_db_instance.postgres.address
    port     = aws_db_instance.postgres.port
  })
}

resource "random_password" "db_readonly_password" {
  length           = 24
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

#trivy:ignore:AVD-AWS-0098 Chave KMS gerenciada pela AWS (aws/secretsmanager) utilizada por otimizacao de custos da ONG ($0 vs $1/mes por CMK).
resource "aws_secretsmanager_secret" "db_readonly_credentials" {
  name                    = "${var.project_name}-${var.environment}-db-readonly-credentials"
  description             = "Credenciais do usuario somente leitura (ong_readonly) para analise de bugs"
  recovery_window_in_days = 7
}

resource "aws_secretsmanager_secret_version" "db_readonly_credentials" {
  secret_id = aws_secretsmanager_secret.db_readonly_credentials.id
  secret_string = jsonencode({
    username = "ong_readonly"
    password = random_password.db_readonly_password.result
    dbname   = var.db_name
    host     = aws_db_instance.postgres.address
    port     = aws_db_instance.postgres.port
  })
}
