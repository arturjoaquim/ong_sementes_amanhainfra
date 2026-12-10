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

variable "database_subnet_ids" {
  type        = list(string)
  description = "Subnets para o RDS Subnet Group"
}

variable "db_name" {
  type        = string
  default     = "ong_db"
  description = "Nome do banco de dados inicial"
}

variable "db_username" {
  type        = string
  default     = "ong_admin"
  description = "Usuário mestre do banco"
}

variable "instance_class" {
  type        = string
  default     = "db.t4g.micro"
  description = "Tipo de instância RDS (ex: db.t4g.micro no Free Tier elegível)"
}

variable "allocated_storage" {
  type        = number
  default     = 20
  description = "Espaço alocado em GB"
}

variable "app_security_group_id" {
  type        = string
  description = "Security Group da aplicação backend que tem permissão para acessar o banco"
}

variable "enable_schedule" {
  type        = bool
  default     = true
  description = "Habilitar desligamento noturno do RDS para economizar custos"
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
