terraform {
  required_version = ">=1.14.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.28.0"
    }
  }
}

terraform {
  backend "s3" {
    bucket = "rogertoledo-remote-state"
    key    = "postgres/terraform.tfstate"
    region = "us-east-1"
  }
}

provider "aws" {
  region = "us-east-1"

  default_tags {
    tags = {
      "Owner"     = "Roger Toledo"
      "ManagedBy" = "Terraform"
    }
  }
}