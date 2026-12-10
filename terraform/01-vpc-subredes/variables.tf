variable "floci_endpoint" {
  description = "Floci API URL"
  type        = string
  default     = "http://localhost:4566"
}

variable "region" {
  type    = string
  default = "us-east-1"
}

variable "vpc_cidr" {
  description = "VPC CIDR block (65,536 IPs with /16)"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "Public subnet (256 IPs with /24)"
  type        = string
  default     = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  description = "Private subnet"
  type        = string
  default     = "10.0.2.0/24"
}
