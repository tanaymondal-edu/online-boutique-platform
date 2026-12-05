terraform {
  required_version = ">=1.17.3"

  cloud {
//    organization = "${{ var.TF_CLOUD_ORGANIZATION }}"

    workspaces {
      tags = ["app:online-boutique"]
    
  }
  }

required_providers {
  aws={
    source = "hashicorp/aws"
    version ="~> 6.75.0"
  }
}
}
provider "aws" {
  region = var.aws_region
}