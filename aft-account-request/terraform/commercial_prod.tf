module "commercial_prod" {
  source = "./modules/aft-account-request"

  control_tower_parameters = {
    AccountEmail              = "acme_commercial_prod@acme.com.vn"
    AccountName               = "acme-commercial-prod"
    ManagedOrganizationalUnit = "Commercial"
    SSOUserEmail              = "acme_commercial_prod@acme.com.vn"
    SSOUserFirstName          = "Commercial Prod"
    SSOUserLastName           = "Admin"
  }

  account_tags = {
    "account" = "acme-commercial-prod"
  }

  change_management_parameters = {
    change_requested_by = "Acme DevOps Team"
    change_reason       = "Create a new account for workload Commercial Prod"
  }

  custom_fields = {
    group = "prod"
  }

  account_customizations_name = "commercial_prod"
}
