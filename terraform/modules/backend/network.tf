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
  name          = "backend"
  force_destroy = true

  dns_config {
    namespace_id = aws_service_discovery_private_dns_namespace.internal.id

    dns_records {
      ttl  = 10
      type = "SRV"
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

  request_parameters = {
    "overwrite:path" = "/$request.path.proxy"
  }
}

resource "aws_apigatewayv2_route" "default" {
  api_id    = aws_apigatewayv2_api.http_api.id
  route_key = "ANY /api/{proxy+}"
  target    = "integrations/${aws_apigatewayv2_integration.ecs.id}"
}

resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.http_api.id
  name        = "$default"
  auto_deploy = true

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.api_gateway_access.arn
    format = jsonencode({
      requestId          = "$context.requestId"
      sourceIp           = "$context.identity.sourceIp"
      requestTime        = "$context.requestTime"
      httpMethod         = "$context.httpMethod"
      path               = "$context.path"
      routeKey           = "$context.routeKey"
      status             = "$context.status"
      responseLength     = "$context.responseLength"
      responseLatency    = "$context.responseLatency"
      integrationStatus  = "$context.integrationStatus"
      integrationLatency = "$context.integrationLatency"
      integrationError   = "$context.integrationErrorMessage"
      errorMessage       = "$context.error.message"
    })
  }

  tags = {
    Environment = var.environment
  }
}
