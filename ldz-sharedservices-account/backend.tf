terraform {
  backend "s3" {
    encrypt      = true
    use_lockfile = true
    region       = "ap-southeast-1"
    bucket       = "acme-ldz-sharedsvc-s3-terraform"
    key          = "terraform.tfstate"
  }
}