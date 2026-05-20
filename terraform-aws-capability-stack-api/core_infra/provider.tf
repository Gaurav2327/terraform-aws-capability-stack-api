terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }

}

provider "aws" {
  region = var.region
  assume_role {
    role_arn    = var.atlantis_role_arn
    external_id = "atlantis-terraform"
  }
}

provider "aws" {
  region = var.region
  alias  = "infrastructure"
  assume_role {
    role_arn    = var.atlantis_artifacts_access_role_arn
    external_id = "atlantis-terraform"
  }
}