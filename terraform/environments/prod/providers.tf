provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Application = "ong-sementes-amanha"
      Project     = "ong-sementes-amanha"
      Environment = var.environment
      ManagedBy   = "terraform"
      CostCenter  = "ong-sementes-amanha"
      Repository  = "arturjoaquim/ong_sementes_amanhainfra"
    }
  }
}
