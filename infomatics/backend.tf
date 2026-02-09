terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.100.0"
    }
    time = {
      source  = "hashicorp/time"
      version = "0.12.1"
    }
    tls = {
      source = "hashicorp/tls"
    }
  }
  
  backend "s3" {
    bucket                   = "project-automation-bucket"
    region                   = "ap-south-1"
    # encrypt                  = true
  }
}
