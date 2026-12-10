variable "floci_endpoint" {
  description = "URL de la API de Floci"
  type        = string
  default     = "http://localhost:4566"
}

variable "region" {
  type    = string
  default = "us-east-1"
}

variable "vpc_cidr" {
  description = "Bloque CIDR de la VPC (65.536 IPs con /16)"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "Subred publica (256 IPs con /24)"
  type        = string
  default     = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  description = "Subred privada"
  type        = string
  default     = "10.0.2.0/24"
}
