variable "aws_region" {
  type        = string
  default     = "us-east-1"
  description = "Região da AWS"
}

variable "environment" {
  type        = string
  default     = "prod"
  description = "Ambiente"
}

variable "project_name" {
  type        = string
  default     = "ong-sementes"
  description = "Identificador base do projeto"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "availability_zones" {
  type    = list(string)
  default = ["us-east-1a", "us-east-1b"]
}

variable "public_subnet_cidrs" {
  type    = list(string)
  default = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "database_subnet_cidrs" {
  type    = list(string)
  default = ["10.0.21.0/24", "10.0.22.0/24"]
}

variable "db_name" {
  type    = string
  default = "ong_db"
}

variable "db_username" {
  type    = string
  default = "ong_admin"
}

variable "cors_allowed_origins" {
  type        = list(string)
  default     = ["https://d1pmilam9kekuu.cloudfront.net"]
  description = "Origens permitidas pelo CORS no backend Spring Boot (URL do CloudFront)"

  validation {
    condition     = length(var.cors_allowed_origins) > 0 && alltrue([for o in var.cors_allowed_origins : can(regex("^https?://", o))])
    error_message = "Informe ao menos uma origem valida iniciando com http:// ou https://."
  }
}

variable "cookie_secure" {
  type        = bool
  default     = true
  description = "Define flag Secure no cookie JSESSIONID em producao HTTPS"
}
