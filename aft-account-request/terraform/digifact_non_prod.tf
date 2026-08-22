module "digifact_non_prod" {
  source = "./modules/aft-account-request"

  control_tower_parameters = {
    AccountEmail              = "acme_digifact_nonprod@acme.com.vn"
    AccountName               = "acme-digifact-nonprod"
    ManagedOrganizationalUnit = "DigiFact"
    SSOUserEmail              = "acme_digifact_nonprod@acme.com.vn"
    SSOUserFirstName          = "DigiFact Non-Prod"
    SSOUserLastName           = "Admin"
  }

  account_tags = {
    "account" = "acme-digifact-nonprod"
  }

  change_management_parameters = {
    change_requested_by = "Acme DevOps Team"
    change_reason       = "Create a new account for workload DigiFact Non-Prod"
  }

  custom_fields = {
    group = "non-prod"
  }

  account_customizations_name = "digifact_non_prod"
}
