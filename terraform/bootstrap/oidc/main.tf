terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Application = "ong-sementes-amanha"
      Project     = "ong-sementes-amanha"
      Environment = "shared"
      ManagedBy   = "terraform"
      CostCenter  = "ong-sementes-amanha"
      Repository  = "arturjoaquim/ong_sementes_amanhainfra"
    }
  }
}

data "aws_caller_identity" "current" {}

# -------------------------------------------------------------------------
# 1. BUCKET S3 SEGURO PARA TERRAFORM REMOTE STATE (COM LOCK NATIVO S3)
# -------------------------------------------------------------------------
resource "aws_s3_bucket" "tfstate" {
  bucket        = var.tfstate_bucket_name
  force_destroy = false
}

resource "aws_s3_bucket_public_access_block" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  versioning_configuration {
    status = "Enabled"
  }
}

# trivy:ignore:AVD-AWS-0132 SSE-S3 (AES256) atende a criptografia em repouso a custo $0; KMS CMK adiciona custo fixo mensal. Compensado por Block Public Access (4 flags true) e versionamento habilitado.
resource "aws_s3_bucket_server_side_encryption_configuration" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# -------------------------------------------------------------------------
# 2. OIDC PROVIDER DO GITHUB ACTIONS (SEM CHAVES ESTATICAS AWS)
# -------------------------------------------------------------------------
resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

# -------------------------------------------------------------------------
# 2.5. SERVICE-LINKED ROLE DO ECS (NECESSARIA EM CONTAS NOVAS)
# -------------------------------------------------------------------------
resource "aws_iam_service_linked_role" "ecs" {
  aws_service_name = "ecs.amazonaws.com"
}
