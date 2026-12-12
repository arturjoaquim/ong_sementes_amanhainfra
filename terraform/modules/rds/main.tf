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

resource "aws_db_subnet_group" "main" {
  name        = "${var.project_name}-${var.environment}-db-subnet-group"
  subnet_ids  = var.database_subnet_ids
  description = "Subnet group para RDS ${var.project_name}"

  tags = {
    Name        = "${var.project_name}-${var.environment}-db-subnet-group"
    Environment = var.environment
  }
}

resource "aws_security_group" "db" {
  name        = "${var.project_name}-${var.environment}-rds-sg"
  description = "Permitir conexao PostgreSQL apenas a partir do backend"
  vpc_id      = var.vpc_id

  ingress {
    description     = "PostgreSQL a partir da app backend"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [var.app_security_group_id]
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-rds-sg"
    Environment = var.environment
  }
}

resource "aws_db_instance" "postgres" {
  identifier            = "${var.project_name}-${var.environment}-db"
  engine                = "postgres"
  engine_version        = "15"
  instance_class        = var.instance_class
  allocated_storage     = var.allocated_storage
  max_allocated_storage = 50
  storage_type          = "gp3"
  storage_encrypted     = true

  db_name  = var.db_name
  username = var.db_username
  password = random_password.master_password.result

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.db.id]

  publicly_accessible                 = false
  skip_final_snapshot                 = true
  deletion_protection                 = true
  iam_database_authentication_enabled = true

  backup_retention_period    = 7
  backup_window              = "03:00-04:00"
  maintenance_window         = "Mon:04:30-Mon:05:30"
  auto_minor_version_upgrade = true

  tags = {
    Name        = "${var.project_name}-${var.environment}-rds"
    Environment = var.environment
  }
}

# -------------------------------------------------------------------------
# AUTOMAÇÃO DE DESLIGAMENTO NOTURNO / FINS DE SEMANA (EVENTBRIDGE SCHEDULER)
# -------------------------------------------------------------------------
resource "aws_iam_role" "rds_scheduler" {
  count                = var.enable_schedule ? 1 : 0
  name                 = "${var.project_name}-${var.environment}-rds-scheduler-role"
  permissions_boundary = var.permissions_boundary_arn

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = { Service = "scheduler.amazonaws.com" }
        Action    = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_policy" "rds_scheduler_policy" {
  count = var.enable_schedule ? 1 : 0
  name  = "${var.project_name}-${var.environment}-rds-scheduler-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "rds:StartDBInstance",
          "rds:StopDBInstance",
          "rds:DescribeDBInstances"
        ]
        Resource = aws_db_instance.postgres.arn
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "rds_scheduler_attach" {
  count      = var.enable_schedule ? 1 : 0
  role       = aws_iam_role.rds_scheduler[0].name
  policy_arn = aws_iam_policy.rds_scheduler_policy[0].arn
}

# Desliga o RDS às 22:05 (após o ECS desligar às 22:00)
resource "aws_scheduler_schedule" "stop_rds" {
  count       = var.enable_schedule ? 1 : 0
  name        = "${var.project_name}-${var.environment}-stop-rds"
  description = "Desliga a instancia RDS as noites e fins de semana"

  flexible_time_window {
    mode = "OFF"
  }

  schedule_expression          = "cron(5 22 ? * MON-FRI *)"
  schedule_expression_timezone = var.schedule_timezone

  target {
    arn      = "arn:aws:scheduler:::aws-sdk:rds:stopDBInstance"
    role_arn = aws_iam_role.rds_scheduler[0].arn
    input = jsonencode({
      DbInstanceIdentifier = aws_db_instance.postgres.id
    })
  }
}

# Liga o RDS às 06:15 (15 minutos antes do ECS ligar às 06:30)
resource "aws_scheduler_schedule" "start_rds" {
  count       = var.enable_schedule ? 1 : 0
  name        = "${var.project_name}-${var.environment}-start-rds"
  description = "Liga a instancia RDS antes do inicio do expediente"

  flexible_time_window {
    mode = "OFF"
  }

  schedule_expression          = "cron(15 6 ? * MON-FRI *)"
  schedule_expression_timezone = var.schedule_timezone

  target {
    arn      = "arn:aws:scheduler:::aws-sdk:rds:startDBInstance"
    role_arn = aws_iam_role.rds_scheduler[0].arn
    input = jsonencode({
      DbInstanceIdentifier = aws_db_instance.postgres.id
    })
  }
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
