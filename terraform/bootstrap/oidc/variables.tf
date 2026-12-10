variable "aws_region" {
  type        = string
  default     = "us-east-1"
  description = "Região da AWS"
}

variable "project_name" {
  type        = string
  default     = "ong-sementes"
  description = "Prefixo base dos recursos do projeto"
}

variable "github_repository" {
  type        = string
  default     = "arturjoaquim/ong_sementes_amanhainfra"
  description = "Repositório GitHub autorizado no OIDC (formato: owner/repo)"
}

variable "tfstate_bucket_name" {
  type        = string
  default     = "ong-sementes-amanha-tfstate"
  description = "Nome globalmente único do bucket S3 para armazenar o terraform.tfstate"
}

variable "backend_github_repository" {
  type        = string
  default     = "arturjoaquim/ong_sementes_amanhadm"
  description = "Repositório GitHub do backend autorizado no OIDC (formato: owner/repo)"
}

variable "frontend_github_repository" {
  type        = string
  default     = "arturjoaquim/ong_sementes_amanhavw"
  description = "Repositório GitHub do frontend autorizado no OIDC (formato: owner/repo)"
}
