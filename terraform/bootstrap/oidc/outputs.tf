output "github_actions_role_arn" {
  description = "ARN da IAM Role de Deploy (Prod) para configurar no secret AWS_TERRAFORM_ROLE_ARN do GitHub"
  value       = aws_iam_role.github_actions_terraform.arn
}

output "github_actions_plan_role_arn" {
  description = "ARN da IAM Role Read-Only (PR Plan) para configurar no secret AWS_TERRAFORM_PLAN_ROLE_ARN do GitHub"
  value       = aws_iam_role.github_actions_terraform_plan.arn
}

output "tfstate_bucket_name" {
  description = "Nome do bucket S3 criado para o backend remoto do Terraform"
  value       = aws_s3_bucket.tfstate.id
}
