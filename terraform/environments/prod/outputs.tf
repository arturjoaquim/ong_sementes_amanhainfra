output "app_url" {
  description = "URL principal da aplicação (CloudFront com Frontend Angular e API /api/* unificados)"
  value       = "https://${module.frontend.cloudfront_domain_name}"
}

output "frontend_s3_bucket" {
  description = "Bucket S3 para onde o build do Angular (dist) deve ser enviado"
  value       = module.frontend.bucket_name
}

output "cloudfront_distribution_id" {
  description = "ID do CloudFront para invalidar cache ao subir novo frontend"
  value       = module.frontend.cloudfront_distribution_id
}

output "api_gateway_endpoint" {
  description = "Endpoint direto do API Gateway HTTP (usado internamente pelo CloudFront)"
  value       = module.backend.api_endpoint
}

output "ecr_repository_url" {
  description = "Repositório ECR para dar push na imagem Docker do backend"
  value       = module.backend.ecr_repository_url
}

output "rds_endpoint" {
  description = "Endpoint do banco de dados PostgreSQL"
  value       = module.rds.db_endpoint
}


output "bastion_instance_id" {
  description = "ID da instancia EC2 Bastion SSM (ligar sob demanda para port-forwarding ao RDS)"
  value       = module.bastion.instance_id
}

output "db_app_secret_arn" {
  description = "ARN do Secret do usuario DML (ong_app) no Secrets Manager"
  value       = module.rds.app_secret_arn
}

output "db_readonly_secret_arn" {
  description = "ARN do Secret do usuario read-only (ong_readonly) no Secrets Manager"
  value       = module.rds.readonly_secret_arn
}

output "attendance_s3_bucket" {
  description = "Bucket S3 privado para armazenamento das listas de presença das oficinas"
  value       = module.backend.attendance_s3_bucket
}
