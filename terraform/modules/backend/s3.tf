# trivy:ignore:AVD-AWS-0089 Bucket privado para listas de presenca; criar outro bucket de access logging nao se justifica no orcamento da ONG.
resource "aws_s3_bucket" "attendance_lists" {
  bucket = "${var.project_name}-${var.environment}-attendance-lists"

  tags = {
    Name        = "${var.project_name}-${var.environment}-attendance-lists"
    Environment = var.environment
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket_public_access_block" "attendance_lists" {
  bucket = aws_s3_bucket.attendance_lists.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# trivy:ignore:AVD-AWS-0132 SSE-S3 (AES256) atende a criptografia em repouso a custo $0; KMS CMK adiciona custo fixo mensal por chave e requisicao.
resource "aws_s3_bucket_server_side_encryption_configuration" "attendance_lists" {
  bucket = aws_s3_bucket.attendance_lists.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_versioning" "attendance_lists" {
  bucket = aws_s3_bucket.attendance_lists.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "attendance_lists" {
  bucket = aws_s3_bucket.attendance_lists.id

  rule {
    id     = "abort-incomplete-multipart-uploads"
    status = "Enabled"

    filter {}

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}
