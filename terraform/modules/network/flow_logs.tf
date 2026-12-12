# -------------------------------------------------------------------------
# VPC FLOW LOGS (CUSTO MINIMO COM EXPURGO AUTOMATICO DE 7 DIAS NO S3)
# -------------------------------------------------------------------------
# trivy:ignore:AVD-AWS-0089 Bucket dedicado para VPC Flow Logs; criar outro bucket de access logging para logs efemeros nao se justifica no orcamento da ONG.
resource "aws_s3_bucket" "flow_logs" {
  bucket        = "${var.project_name}-${var.environment}-vpc-flow-logs"
  force_destroy = true

  tags = {
    Name        = "${var.project_name}-${var.environment}-vpc-flow-logs"
    Environment = var.environment
  }
}

resource "aws_s3_bucket_public_access_block" "flow_logs" {
  bucket = aws_s3_bucket.flow_logs.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# trivy:ignore:AVD-AWS-0132 SSE-S3 (AES256) atende a criptografia em repouso a custo $0; KMS CMK adiciona custo fixo mensal fora do orcamento da ONG.
resource "aws_s3_bucket_server_side_encryption_configuration" "flow_logs" {
  bucket = aws_s3_bucket.flow_logs.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_versioning" "flow_logs" {
  bucket = aws_s3_bucket.flow_logs.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "flow_logs" {
  bucket = aws_s3_bucket.flow_logs.id

  rule {
    id     = "expire-vpc-flow-logs-7d"
    status = "Enabled"

    filter {}

    expiration {
      days = 7
    }

    noncurrent_version_expiration {
      noncurrent_days = 7
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 1
    }
  }
}

resource "aws_flow_log" "vpc_rejects" {
  vpc_id                   = aws_vpc.main.id
  log_destination          = aws_s3_bucket.flow_logs.arn
  log_destination_type     = "s3"
  traffic_type             = "REJECT"
  max_aggregation_interval = 600

  tags = {
    Name        = "${var.project_name}-${var.environment}-vpc-flow-logs"
    Environment = var.environment
  }
}
