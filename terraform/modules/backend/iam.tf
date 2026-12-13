# IAM Role para execução da Task (Permite puxar imagem do ECR, gravar logs e buscar secrets)
resource "aws_iam_role" "ecs_execution_role" {
  name                 = "${var.project_name}-${var.environment}-ecs-execution-role"
  permissions_boundary = var.permissions_boundary_arn

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_execution_policy" {
  role       = aws_iam_role.ecs_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# Política concedendo acesso ao Secrets Manager
resource "aws_iam_policy" "secrets_read_policy" {
  name        = "${var.project_name}-${var.environment}-secrets-read-policy"
  description = "Permite ao ECS Fargate recuperar a senha do banco do Secrets Manager"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = ["secretsmanager:GetSecretValue"]
        Resource = [
          var.db_secret_arn,
          var.db_app_secret_arn,
          var.db_readonly_secret_arn,
          aws_secretsmanager_secret.mail_credentials.arn,
          aws_secretsmanager_secret.admin_bootstrap.arn
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "secrets_policy_attachment" {
  role       = aws_iam_role.ecs_execution_role.name
  policy_arn = aws_iam_policy.secrets_read_policy.arn
}

# IAM Role para o contêiner em si
resource "aws_iam_role" "ecs_task_role" {
  name                 = "${var.project_name}-${var.environment}-ecs-task-role"
  permissions_boundary = var.permissions_boundary_arn

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      }
    ]
  })
}
