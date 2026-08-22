terraform {
  backend "s3" {
    encrypt      = true
    use_lockfile = true
    region       = "ap-southeast-1"
    bucket       = "acme-ldz-master-s3-terraform"
    key          = "devops-terraform.tfstate"
  }
}