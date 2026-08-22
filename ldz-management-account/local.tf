data "aws_caller_identity" "current" {}

locals {
  region                     = "ap-southeast-1"
  account_id                 = data.aws_caller_identity.current.account_id
  shared_services_account_id = "444444444444"
  root_id                    = "r-1gnp"

  ## Tags
  tags = {
    terraform  = true
    managed_by = "devops"
    account    = "management_account"
  }
}