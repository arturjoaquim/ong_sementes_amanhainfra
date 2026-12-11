terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
  }

  # Configurar o backend S3 remoto com criptografia e lock nativo (Terraform >= 1.10):
  # Certifique-se de que o bucket S3 possua Block Public Access, Versionamento e SSE-AES256/KMS.
  backend "s3" {
    bucket       = "ong-sementes-amanha-tfstate"
    key          = "prod/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Application = "ong-sementes-amanha"
      Project     = "ong-sementes-amanha"
      Environment = var.environment
      ManagedBy   = "terraform"
      CostCenter  = "ong-sementes-amanha"
      Repository  = "arturjoaquim/ong_sementes_amanhainfra"
    }
  }
}

data "aws_caller_identity" "current" {}

locals {
  workload_permissions_boundary_arn = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:policy/${var.project_name}-workload-permissions-boundary"
}

# 1. Módulo de Rede Otimizado (Sem NAT Gateway: Economia de ~$33/mês)
module "network" {
  source = "../../modules/network"

  environment           = var.environment
  project_name          = var.project_name
  vpc_cidr              = var.vpc_cidr
  availability_zones    = var.availability_zones
  public_subnet_cidrs   = var.public_subnet_cidrs
  database_subnet_cidrs = var.database_subnet_cidrs
}

# 2. Módulo de Banco de Dados RDS PostgreSQL com AWS Secrets Manager + Agendamento Noturno
module "rds" {
  source = "../../modules/rds"

  environment              = var.environment
  project_name             = var.project_name
  vpc_id                   = module.network.vpc_id
  database_subnet_ids      = module.network.database_subnet_ids
  app_security_group_id    = module.backend.ecs_security_group_id
  db_name                  = var.db_name
  db_username              = var.db_username
  enable_schedule          = true
  permissions_boundary_arn = local.workload_permissions_boundary_arn
}

# 3. Módulo Backend Serverless (ECR, ECS Fargate, API Gateway HTTP com VPC Link e Cloud Map)
# Suporta escalar para N tarefas sem necessidade de ALB e com CUSTO FIXO = $0/MÊS
module "backend" {
  source = "../../modules/backend"

  environment              = var.environment
  project_name             = var.project_name
  vpc_id                   = module.network.vpc_id
  app_subnet_ids           = module.network.public_subnet_ids
  db_host                  = module.rds.db_address
  db_name                  = var.db_name
  db_username              = var.db_username
  db_secret_arn            = module.rds.secret_arn
  db_app_secret_arn        = module.rds.app_secret_arn
  db_readonly_secret_arn   = module.rds.readonly_secret_arn
  enable_schedule          = true
  permissions_boundary_arn = local.workload_permissions_boundary_arn
}

# 4. Módulo Frontend Angular & Roteamento Unificado (CloudFront CDN + S3 + Rota /api/*)
# Ponto de entrada único para Frontend e Backend: Zero taxas fixas e sem problemas de CORS!
module "frontend" {
  source = "../../modules/frontend"

  environment  = var.environment
  project_name = var.project_name
  api_endpoint = module.backend.api_endpoint
}

# 5. Bastion EC2 SSM sob demanda (t4g.nano, stopped por padrão = custo $0)
module "bastion" {
  source = "../../modules/bastion"

  environment              = var.environment
  project_name             = var.project_name
  vpc_id                   = module.network.vpc_id
  subnet_id                = module.network.public_subnet_ids[0]
  rds_security_group_id    = module.rds.db_security_group_id
  instance_state           = "stopped"
  permissions_boundary_arn = local.workload_permissions_boundary_arn
}
