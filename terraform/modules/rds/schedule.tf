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
      DbInstanceIdentifier = aws_db_instance.postgres.identifier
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
      DbInstanceIdentifier = aws_db_instance.postgres.identifier
    })
  }
}
