output "github_actions_role_arn" {
  description = "ARN da IAM Role para configurar no secret AWS_TERRAFORM_ROLE_ARN do GitHub"
  value       = aws_iam_role.github_actions_terraform.arn
}

output "tfstate_bucket_name" {
  description = "Nome do bucket S3 criado para o backend remoto do Terraform"
  value       = aws_s3_bucket.tfstate.id
}
