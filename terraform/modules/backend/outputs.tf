output "ecr_repository_url" {
  description = "URL do repositorio ECR onde o Spring Boot buildado deve ser publicado"
  value       = aws_ecr_repository.backend.repository_url
}

output "api_endpoint" {
  description = "Endpoint HTTP Serverless (API Gateway) para o Backend Spring Boot"
  value       = aws_apigatewayv2_stage.default.invoke_url
}

output "api_id" {
  description = "ID da API Gateway HTTP"
  value       = aws_apigatewayv2_api.http_api.id
}

output "ecs_security_group_id" {
  description = "Security group do backend (necessário para liberar porta no RDS)"
  value       = aws_security_group.ecs.id
}

output "attendance_s3_bucket" {
  description = "Nome do bucket S3 privado para listas de presença"
  value       = aws_s3_bucket.attendance_lists.id
}
