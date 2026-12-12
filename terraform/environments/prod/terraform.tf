terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
  }

  # Configurar o backend S3 remoto com criptografia e lock nativo (Terraform >= 1.10):
  # Certifique-se de que o bucket S3 possua Block Public Access, Versionamento e SSE-AES256/KMS.
  backend "s3" {
    bucket       = "ong-sementes-amanha-tfstate"
    key          = "prod/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
