resource "aws_ecr_repository" "backend" {
  name                 = "${var.project_name}-${var.environment}-backend"
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-ecr"
    Environment = var.environment
  }
}

resource "aws_ecr_lifecycle_policy" "backend" {
  repository = aws_ecr_repository.backend.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Expirar imagens sem tag apos 1 dia"
        selection = {
          tagStatus   = "untagged"
          countType   = "sinceImagePushed"
          countUnit   = "days"
          countNumber = 1
        }
        action = {
          type = "expire"
        }
      },
      {
        rulePriority = 2
        description  = "Manter apenas as 10 imagens mais recentes"
        selection = {
          tagStatus   = "any"
          countType   = "imageCountMoreThan"
          countNumber = 10
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}

# ECS Cluster
resource "aws_ecs_cluster" "main" {
  name = "${var.project_name}-${var.environment}-cluster"

  tags = {
    Name        = "${var.project_name}-${var.environment}-cluster"
    Environment = var.environment
  }
}

# CloudWatch Log Group
resource "aws_cloudwatch_log_group" "ecs" {
  name              = "/ecs/${var.project_name}-${var.environment}-backend"
  retention_in_days = 14

  tags = {
    Environment = var.environment
  }
}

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
          var.db_readonly_secret_arn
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

# -------------------------------------------------------------------------
# AWS CLOUD MAP (SERVICE DISCOVERY PRIVADO PARA ECS)
# Permite balancear entre N réplicas Fargate via DNS privado
# -------------------------------------------------------------------------
resource "aws_service_discovery_private_dns_namespace" "internal" {
  name        = "internal.local"
  description = "Service discovery privado para ECS Fargate"
  vpc         = var.vpc_id

  tags = {
    Name        = "${var.project_name}-${var.environment}-sd"
    Environment = var.environment
  }
}

resource "aws_service_discovery_service" "backend" {
  name = "backend"

  dns_config {
    namespace_id = aws_service_discovery_private_dns_namespace.internal.id

    dns_records {
      ttl  = 10
      type = "A"
    }

    routing_policy = "MULTIVALUE"
  }

  health_check_custom_config {
    failure_threshold = 1
  }

  tags = {
    Environment = var.environment
  }
}

# -------------------------------------------------------------------------
# API GATEWAY HTTP (SERVERLESS - SUBSTITUI O ALB: CUSTO FIXO = $0/MÊS)
# Suporta balanceamento automático para múltiplas instâncias via VPC Link
# -------------------------------------------------------------------------
resource "aws_security_group" "vpc_link" {
  name        = "${var.project_name}-${var.environment}-vpc-link-sg"
  description = "Security group do VPC Link para API Gateway"
  vpc_id      = var.vpc_id

  egress {
    description = "Permitir comunicacao com o ECS Fargate na porta da aplicacao"
    from_port   = var.container_port
    to_port     = var.container_port
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-vpc-link-sg"
    Environment = var.environment
  }
}

resource "aws_apigatewayv2_vpc_link" "ecs" {
  name               = "${var.project_name}-${var.environment}-vpc-link"
  security_group_ids = [aws_security_group.vpc_link.id]
  subnet_ids         = var.app_subnet_ids

  tags = {
    Name        = "${var.project_name}-${var.environment}-vpc-link"
    Environment = var.environment
  }
}

# Security Group do ECS Backend
resource "aws_security_group" "ecs" {
  name        = "${var.project_name}-${var.environment}-ecs-sg"
  description = "Trafego para aplicacao vindo apenas do VPC Link (API Gateway)"
  vpc_id      = var.vpc_id

  ingress {
    description     = "Trafego da aplicacao vindo do VPC Link"
    from_port       = var.container_port
    to_port         = var.container_port
    protocol        = "tcp"
    security_groups = [aws_security_group.vpc_link.id]
  }

  # trivy:ignore:AVD-AWS-0104 Necessario para tasks Fargate acessarem ECR, Secrets Manager e CloudWatch Logs via IGW sem custo de NAT Gateway ou VPC Endpoints; ingress auditado e restrito exclusivamente ao VPC Link na porta da aplicacao.
  egress {
    description = "Saida irrestrita (ECR, Secrets Manager, CloudWatch e RDS)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-ecs-sg"
    Environment = var.environment
  }
}

resource "aws_apigatewayv2_api" "http_api" {
  name          = "${var.project_name}-${var.environment}-http-api"
  protocol_type = "HTTP"

  tags = {
    Name        = "${var.project_name}-${var.environment}-http-api"
    Environment = var.environment
  }
}

resource "aws_apigatewayv2_integration" "ecs" {
  api_id             = aws_apigatewayv2_api.http_api.id
  integration_type   = "HTTP_PROXY"
  integration_uri    = aws_service_discovery_service.backend.arn
  integration_method = "ANY"
  connection_type    = "VPC_LINK"
  connection_id      = aws_apigatewayv2_vpc_link.ecs.id
}

resource "aws_apigatewayv2_route" "default" {
  api_id    = aws_apigatewayv2_api.http_api.id
  route_key = "$default"
  target    = "integrations/${aws_apigatewayv2_integration.ecs.id}"
}

# trivy:ignore:AVD-AWS-0017 Criptografia padrao do CloudWatch Logs atende a custo $0; KMS CMK adiciona custo fixo mensal fora do orcamento da ONG.
resource "aws_cloudwatch_log_group" "api_gateway_access" {
  name              = "/aws/apigateway/${var.project_name}-${var.environment}-http-api"
  retention_in_days = 7

  tags = {
    Name        = "${var.project_name}-${var.environment}-apigw-access-logs"
    Environment = var.environment
  }
}

resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.http_api.id
  name        = "$default"
  auto_deploy = true

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.api_gateway_access.arn
    format = jsonencode({
      requestId      = "$context.requestId"
      sourceIp       = "$context.identity.sourceIp"
      requestTime    = "$context.requestTime"
      httpMethod     = "$context.httpMethod"
      routeKey       = "$context.routeKey"
      status         = "$context.status"
      responseLength = "$context.responseLength"
    })
  }

  tags = {
    Environment = var.environment
  }
}

# Task Definition Fargate com Injeção Segura via Secrets Manager
resource "aws_ecs_task_definition" "backend" {
  family                   = "${var.project_name}-${var.environment}-backend"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = tostring(var.cpu)
  memory                   = tostring(var.memory)
  execution_role_arn       = aws_iam_role.ecs_execution_role.arn
  task_role_arn            = aws_iam_role.ecs_task_role.arn

  container_definitions = jsonencode([
    {
      name      = "erp_back"
      image     = "${aws_ecr_repository.backend.repository_url}:${var.image_tag}"
      essential = true
      portMappings = [
        {
          containerPort = var.container_port
          hostPort      = var.container_port
          protocol      = "tcp"
        }
      ]
      environment = [
        { name = "SPRING_PROFILES_ACTIVE", value = "prod" },
        { name = "SPRING_FLYWAY_ENABLED", value = "false" }
      ]
      secrets = [
        {
          name      = "DB_HOST"
          valueFrom = "${var.db_app_secret_arn}:host::"
        },
        {
          name      = "POSTGRES_DB"
          valueFrom = "${var.db_app_secret_arn}:dbname::"
        },
        {
          name      = "DB_APP_USER"
          valueFrom = "${var.db_app_secret_arn}:username::"
        },
        {
          name      = "DB_APP_PASSWORD"
          valueFrom = "${var.db_app_secret_arn}:password::"
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.ecs.name
          "awslogs-region"        = "us-east-1"
          "awslogs-stream-prefix" = "backend"
        }
      }
    }
  ])

  lifecycle {
    ignore_changes = [container_definitions]
  }
}

# Task Definition efemera para execucao isolada de migrations Flyway (ECS RunTask)
resource "aws_ecs_task_definition" "migration" {
  family                   = "${var.project_name}-${var.environment}-migration"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = tostring(var.cpu)
  memory                   = tostring(var.memory)
  execution_role_arn       = aws_iam_role.ecs_execution_role.arn
  task_role_arn            = aws_iam_role.ecs_task_role.arn

  container_definitions = jsonencode([
    {
      name      = "erp_back"
      image     = "${aws_ecr_repository.backend.repository_url}:${var.image_tag}"
      essential = true
      environment = [
        { name = "SPRING_PROFILES_ACTIVE", value = "prod" },
        { name = "SPRING_MAIN_WEB_APPLICATION_TYPE", value = "none" },
        { name = "SPRING_FLYWAY_ENABLED", value = "true" },
        { name = "APP_MIGRATION_ONLY", value = "true" }
      ]
      secrets = [
        {
          name      = "DB_HOST"
          valueFrom = "${var.db_secret_arn}:host::"
        },
        {
          name      = "POSTGRES_DB"
          valueFrom = "${var.db_secret_arn}:dbname::"
        },
        {
          name      = "FLYWAY_USER"
          valueFrom = "${var.db_secret_arn}:username::"
        },
        {
          name      = "FLYWAY_PASSWORD"
          valueFrom = "${var.db_secret_arn}:password::"
        },
        {
          name      = "DB_APP_USER"
          valueFrom = "${var.db_app_secret_arn}:username::"
        },
        {
          name      = "DB_APP_PASSWORD"
          valueFrom = "${var.db_app_secret_arn}:password::"
        },
        {
          name      = "DB_READONLY_PASSWORD"
          valueFrom = "${var.db_readonly_secret_arn}:password::"
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.ecs.name
          "awslogs-region"        = "us-east-1"
          "awslogs-stream-prefix" = "migration"
        }
      }
    }
  ])

  lifecycle {
    ignore_changes = [container_definitions]
  }
}

# ECS Service Fargate integrado ao Cloud Map
resource "aws_ecs_service" "backend" {
  name            = "${var.project_name}-${var.environment}-backend-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.backend.arn
  desired_count   = var.desired_count
  launch_type     = "FARGATE"
  propagate_tags  = "SERVICE"

  network_configuration {
    subnets          = var.app_subnet_ids
    security_groups  = [aws_security_group.ecs.id]
    assign_public_ip = true
  }

  service_registries {
    registry_arn = aws_service_discovery_service.backend.arn
  }

  tags = {
    Environment = var.environment
  }

  lifecycle {
    ignore_changes = [task_definition]
  }
}

# -------------------------------------------------------------------------
# OTIMIZACAO DE CUSTOS: AGENDAMENTO NOTURNO / FINS DE SEMANA
# -------------------------------------------------------------------------
resource "aws_appautoscaling_target" "ecs_target" {
  count              = var.enable_schedule ? 1 : 0
  max_capacity       = 4
  min_capacity       = 0
  resource_id        = "service/${aws_ecs_cluster.main.name}/${aws_ecs_service.backend.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

# Desliga as tarefas as 22:00 (Segunda a Sexta) e Fins de semana
resource "aws_appautoscaling_scheduled_action" "scale_down" {
  count              = var.enable_schedule ? 1 : 0
  name               = "${var.project_name}-${var.environment}-scale-down"
  service_namespace  = aws_appautoscaling_target.ecs_target[0].service_namespace
  resource_id        = aws_appautoscaling_target.ecs_target[0].resource_id
  scalable_dimension = aws_appautoscaling_target.ecs_target[0].scalable_dimension
  schedule           = "cron(0 22 ? * MON-FRI *)"
  timezone           = var.schedule_timezone

  scalable_target_action {
    min_capacity = 0
    max_capacity = 0
  }
}

# Liga as tarefas as 06:30 da manha (Segunda a Sexta)
resource "aws_appautoscaling_scheduled_action" "scale_up" {
  count              = var.enable_schedule ? 1 : 0
  name               = "${var.project_name}-${var.environment}-scale-up"
  service_namespace  = aws_appautoscaling_target.ecs_target[0].service_namespace
  resource_id        = aws_appautoscaling_target.ecs_target[0].resource_id
  scalable_dimension = aws_appautoscaling_target.ecs_target[0].scalable_dimension
  schedule           = "cron(30 6 ? * MON-FRI *)"
  timezone           = var.schedule_timezone

  scalable_target_action {
    min_capacity = 1
    max_capacity = 4
  }
}
