terraform {
  backend "s3" {
    bucket  = "davy-terraform-state-storage"
    key     = "prod-terraform.tfstate"
    region  = "us-east-1"
    encrypt = true
  }
}