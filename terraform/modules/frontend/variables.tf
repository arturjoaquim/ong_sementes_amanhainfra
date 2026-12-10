variable "environment" {
  type        = string
  description = "Ambiente"
}

variable "project_name" {
  type        = string
  description = "Nome do projeto"
}

variable "price_class" {
  type        = string
  default     = "PriceClass_100" # Apenas US, Canadá e Europa (menor custo)
  description = "Classe de preço CloudFront"
}

variable "api_endpoint" {
  type        = string
  description = "Endpoint do API Gateway para roteamento das chamadas /api/*"
}
