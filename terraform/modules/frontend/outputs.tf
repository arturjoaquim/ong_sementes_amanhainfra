output "bucket_name" {
  description = "Nome do bucket S3 onde é feito o deploy dos estáticos do Angular"
  value       = aws_s3_bucket.frontend.id
}

output "cloudfront_domain_name" {
  description = "Domínio público gerado pelo CloudFront (ex: d111111abcdef8.cloudfront.net)"
  value       = aws_cloudfront_distribution.cdn.domain_name
}

output "cloudfront_distribution_id" {
  description = "ID da distribuição do CloudFront (útil para invalidar cache no CI/CD)"
  value       = aws_cloudfront_distribution.cdn.id
}
