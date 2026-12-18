# =========================================================================
# PERMISSIONS BOUNDARY (TETO DE RUNTIME PARA ROLES CRIADAS PELO TERRAFORM)
# Nao concede permissoes por si so; limita o teto maximo das roles de
# aplicacao/servicos (ECS, Bastion SSM, EventBridge Scheduler).
# =========================================================================

# -------------------------------------------------------------------------
# 3. PERMISSIONS BOUNDARY PARA ROLES CRIADAS PELO TERRAFORM
# Impede escalonamento de privilegio em roles da aplicacao
# -------------------------------------------------------------------------
resource "aws_iam_policy" "workload_boundary" {
  name        = "${var.project_name}-workload-permissions-boundary"
  description = "Permissions boundary para roles de workload criadas pelo Terraform"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowWorkloadRuntimeServices"
        Effect = "Allow"
        Action = [
          "ecr:GetAuthorizationToken",
          "ecr:BatchCheckLayerAvailability",
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "secretsmanager:GetSecretValue",
          "s3:PutObject",
          "s3:GetObject",
          "s3:DeleteObject",
          "rds:StartDBInstance",
          "rds:StopDBInstance",
          "rds:DescribeDBInstances",
          "ssm:UpdateInstanceInformation",
          "ssmmessages:CreateControlChannel",
          "ssmmessages:CreateDataChannel",
          "ssmmessages:OpenControlChannel",
          "ssmmessages:OpenDataChannel",
          "ec2messages:AcknowledgeMessage",
          "ec2messages:DeleteMessage",
          "ec2messages:FailMessage",
          "ec2messages:GetEndpoint",
          "ec2messages:GetMessages",
          "ec2messages:SendReply"
        ]
        Resource = "*"
      }
    ]
  })
}
