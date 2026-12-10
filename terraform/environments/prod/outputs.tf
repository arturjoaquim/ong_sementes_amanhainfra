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
