# tells terraform to store state file on s3
terraform {
  backend "s3" {
    bucket = "cicd-terraform-state-shani"
    dynamodb_table = "state-lock"
    key = "state/terraform.tfstate"
    region = "eu-central-1"
    encrypt = true
  }
}
