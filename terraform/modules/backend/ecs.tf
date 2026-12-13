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

# trivy:ignore:AVD-AWS-0017 Criptografia padrao do CloudWatch Logs atende a custo $0; KMS CMK adiciona custo fixo mensal fora do orcamento da ONG.
resource "aws_cloudwatch_log_group" "api_gateway_access" {
  name              = "/aws/apigateway/${var.project_name}-${var.environment}-http-api"
  retention_in_days = 7

  tags = {
    Name        = "${var.project_name}-${var.environment}-apigw-access-logs"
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
      environment = concat(
        [
          { name = "SPRING_PROFILES_ACTIVE", value = "prod" },
          { name = "SPRING_FLYWAY_ENABLED", value = "false" },
          { name = "COOKIE_SECURE", value = tostring(var.cookie_secure) }
        ],
        length(var.cors_allowed_origins) > 0 ? [
          { name = "CORS_ALLOWED_ORIGINS", value = join(",", var.cors_allowed_origins) }
        ] : []
      )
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
          name      = "SPRING_DATASOURCE_USERNAME"
          valueFrom = "${var.db_secret_arn}:username::"
        },
        {
          name      = "SPRING_DATASOURCE_PASSWORD"
          valueFrom = "${var.db_secret_arn}:password::"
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
    registry_arn   = aws_service_discovery_service.backend.arn
    container_name = "erp_back"
    container_port = var.container_port
  }

  tags = {
    Environment = var.environment
  }

  lifecycle {
    ignore_changes = [task_definition]
  }
}
