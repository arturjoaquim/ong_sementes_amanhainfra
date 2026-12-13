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
  db_secret_arn            = module.rds.secret_arn
  db_app_secret_arn        = module.rds.app_secret_arn
  db_readonly_secret_arn   = module.rds.readonly_secret_arn
  cors_allowed_origins     = var.cors_allowed_origins
  cookie_secure            = var.cookie_secure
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
