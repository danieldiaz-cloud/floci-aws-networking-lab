terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Point the AWS provider at Floci (API on port 4566; 4500 is only the dashboard).
provider "aws" {
  region     = var.region
  access_key = "test"
  secret_key = "test"

  # Floci is not real AWS: disable the checks that query real services.
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true

  endpoints {
    ec2 = var.floci_endpoint
    sts = var.floci_endpoint
  }
}
