terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.80.0"
    }
  }

  required_version = ">= 1.10.0"
}

provider "aws" {
  region = var.region
}

provider "aws" {
  alias  = "network_account"
  region = var.region
  assume_role {
    role_arn = "arn:aws:iam::${var.network_account_id}:role/AWSAFTExecution"
  }
}