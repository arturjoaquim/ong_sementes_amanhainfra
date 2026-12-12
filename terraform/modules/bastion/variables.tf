variable "project_name" {
  type        = string
  description = "Prefixo base do projeto"
}

variable "environment" {
  type        = string
  description = "Ambiente (ex: prod)"
}

variable "vpc_id" {
  type        = string
  description = "ID da VPC"
}

variable "subnet_id" {
  type        = string
  description = "ID da subnet publica (para egress ao SSM sem NAT Gateway)"
}

variable "rds_security_group_id" {
  type        = string
  description = "ID do Security Group do RDS PostgreSQL"
}

variable "instance_type" {
  type        = string
  default     = "t4g.nano"
  description = "Tipo da instancia EC2 Bastion (ARM64 Graviton)"
}

variable "instance_state" {
  type        = string
  default     = "stopped"
  description = "Estado desejado da instancia (stopped por padrao para custo zero)"
}

variable "permissions_boundary_arn" {
  type        = string
  default     = null
  description = "ARN do permissions boundary para a IAM Role do Bastion"
}
