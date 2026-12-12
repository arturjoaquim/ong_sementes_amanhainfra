# =========================================================================
# IAM ROLES OIDC DE DEPLOY DAS APLICACOES (ong_sementes_amanhadm & vw)
# =========================================================================

# -------------------------------------------------------------------------
# 6. IAM ROLE OIDC DE DEPLOY DO BACKEND (ECR + ECS FARGATE) - PROD
# -------------------------------------------------------------------------
data "aws_iam_policy_document" "github_assume_role_backend_deploy" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:${var.backend_github_repository}:environment:prod"]
    }
  }
}

resource "aws_iam_role" "github_actions_backend_deploy" {
  name                 = "${var.project_name}-github-actions-backend-deploy"
  description          = "IAM Role OIDC de menor privilegio para deploy do backend Spring Boot no ECR e ECS Fargate"
  assume_role_policy   = data.aws_iam_policy_document.github_assume_role_backend_deploy.json
  max_session_duration = 3600
}

resource "aws_iam_policy" "github_actions_backend_deploy" {
  name        = "${var.project_name}-github-actions-backend-deploy-policy"
  description = "Permite push de imagens no ECR e force-new-deployment no ECS Fargate do backend"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "AllowECRAuthorizationToken"
        Effect   = "Allow"
        Action   = ["ecr:GetAuthorizationToken"]
        Resource = "*"
      },
      {
        Sid    = "AllowECRPushBackendRepository"
        Effect = "Allow"
        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:CompleteLayerUpload",
          "ecr:InitiateLayerUpload",
          "ecr:PutImage",
          "ecr:UploadLayerPart",
          "ecr:BatchGetImage",
          "ecr:GetDownloadUrlForLayer"
        ]
        Resource = "arn:aws:ecr:${var.aws_region}:${data.aws_caller_identity.current.account_id}:repository/${var.project_name}*"
      },
      {
        Sid    = "AllowECSServiceUpdateAndWait"
        Effect = "Allow"
        Action = [
          "ecs:UpdateService",
          "ecs:DescribeServices",
          "ecs:RunTask",
          "ecs:DescribeTasks"
        ]
        Resource = [
          "arn:aws:ecs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:service/${var.project_name}*/*",
          "arn:aws:ecs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:task-definition/${var.project_name}*:*",
          "arn:aws:ecs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:task/${var.project_name}*/*"
        ]
      },
      {
        Sid    = "AllowECSTaskDefinitionRegister"
        Effect = "Allow"
        Action = [
          "ecs:DescribeTaskDefinition",
          "ecs:RegisterTaskDefinition"
        ]
        Resource = "*"
      },
      {
        Sid    = "AllowPassECSRoles"
        Effect = "Allow"
        Action = [
          "iam:PassRole"
        ]
        Resource = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/${var.project_name}-*-ecs-*"
        Condition = {
          StringEquals = {
            "iam:PassedToService" = "ecs-tasks.amazonaws.com"
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "github_actions_backend_deploy" {
  role       = aws_iam_role.github_actions_backend_deploy.name
  policy_arn = aws_iam_policy.github_actions_backend_deploy.arn
}

# -------------------------------------------------------------------------
# 7. IAM ROLE OIDC DE DEPLOY DO FRONTEND (S3 + CLOUDFRONT) - PROD
# -------------------------------------------------------------------------
data "aws_iam_policy_document" "github_assume_role_frontend_deploy" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:${var.frontend_github_repository}:environment:prod"]
    }
  }
}

resource "aws_iam_role" "github_actions_frontend_deploy" {
  name                 = "${var.project_name}-github-actions-frontend-deploy"
  description          = "IAM Role OIDC de menor privilegio para deploy do frontend Angular no S3 e invalidacao no CloudFront"
  assume_role_policy   = data.aws_iam_policy_document.github_assume_role_frontend_deploy.json
  max_session_duration = 3600
}

resource "aws_iam_policy" "github_actions_frontend_deploy" {
  name        = "${var.project_name}-github-actions-frontend-deploy-policy"
  description = "Permite sync no bucket S3 de assets do frontend e criacao de invalidacao no CloudFront"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowS3FrontendBucketList"
        Effect = "Allow"
        Action = [
          "s3:ListBucket"
        ]
        Resource = "arn:aws:s3:::${var.project_name}*-frontend-assets"
      },
      {
        Sid    = "AllowS3FrontendObjectsWrite"
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:GetObject"
        ]
        Resource = "arn:aws:s3:::${var.project_name}*-frontend-assets/*"
      },
      {
        Sid    = "AllowCloudFrontInvalidation"
        Effect = "Allow"
        Action = [
          "cloudfront:CreateInvalidation",
          "cloudfront:GetInvalidation"
        ]
        Resource = "arn:aws:cloudfront::${data.aws_caller_identity.current.account_id}:distribution/*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "github_actions_frontend_deploy" {
  role       = aws_iam_role.github_actions_frontend_deploy.name
  policy_arn = aws_iam_policy.github_actions_frontend_deploy.arn
}
