variable "environment" {
  type        = string
  description = "Ambiente"
}

variable "project_name" {
  type        = string
  description = "Nome do projeto"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "app_subnet_ids" {
  type        = list(string)
  description = "Subnets onde rodam as tarefas ECS Fargate e o VPC Link"
}

variable "container_port" {
  type        = number
  default     = 8080
  description = "Porta do container Spring Boot"
}

variable "image_tag" {
  type        = string
  default     = "1.0.0"
  description = "Tag específica da imagem Docker no ECR (evite usar latest em produção)"
}

variable "cpu" {
  type        = number
  default     = 256
  description = "Unidades de CPU para Fargate (256 = 0.25 vCPU)"
}

variable "memory" {
  type        = number
  default     = 512
  description = "Memória em MB para Fargate (512 MB)"
}

variable "desired_count" {
  type        = number
  default     = 1
  description = "Quantidade de réplicas ativas"
}

variable "db_secret_arn" {
  type        = string
  description = "ARN do Secrets Manager contendo a senha e credenciais do banco"
}

variable "enable_schedule" {
  type        = bool
  default     = true
  description = "Habilitar desligamento noturno das tarefas para economizar custos"
}

variable "schedule_timezone" {
  type        = string
  default     = "America/Sao_Paulo"
  description = "Fuso horário do agendador"
}

variable "permissions_boundary_arn" {
  type        = string
  default     = null
  description = "ARN da Permissions Boundary exigida pela policy IAM de deploy"
}


variable "db_app_secret_arn" {
  type        = string
  description = "ARN do Secret do usuario DML (ong_app) no Secrets Manager"
}

variable "db_readonly_secret_arn" {
  type        = string
  description = "ARN do Secret do usuario read-only (ong_readonly) no Secrets Manager"
}

variable "cors_allowed_origins" {
  type        = list(string)
  description = "Lista de origens HTTPS permitidas pelo CORS no backend Spring Boot"

  validation {
    condition     = length(var.cors_allowed_origins) > 0 && alltrue([for o in var.cors_allowed_origins : can(regex("^https?://", o))])
    error_message = "Informe ao menos uma origem valida iniciando com http:// ou https://."
  }
}

variable "cookie_secure" {
  type        = bool
  default     = true
  description = "Define flag Secure no cookie JSESSIONID (true em producao HTTPS)"
}
