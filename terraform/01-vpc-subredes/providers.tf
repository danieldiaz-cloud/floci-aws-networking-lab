terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Apuntamos el provider de AWS a Floci (API en el puerto 4566; el 4500 es solo el dashboard).
provider "aws" {
  region     = var.region
  access_key = "test"
  secret_key = "test"

  # Floci no es AWS real: desactivamos validaciones que consultan servicios reales.
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true

  endpoints {
    ec2 = var.floci_endpoint
    sts = var.floci_endpoint
  }
}
