variable "aws_region" {
  type        = string
  default     = "us-east-1"
  description = "Região da AWS"
}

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

variable "mail_host" {
  type        = string
  default     = "smtp-relay.brevo.com"
  description = "Host do servidor SMTP para envio de e-mails"
}

variable "mail_port" {
  type        = number
  default     = 587
  description = "Porta do servidor SMTP (587 com STARTTLS)"
}

variable "mail_from" {
  type        = string
  default     = "noreply.ajobrsis@gmail.com"
  description = "Endereco de e-mail remetente padrao"
}

variable "mail_enabled" {
  type        = bool
  default     = true
  description = "Habilita o envio de e-mails pelo backend"
}
