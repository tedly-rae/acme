module "digiretail_non_prod" {
  source = "./modules/aft-account-request"

  control_tower_parameters = {
    AccountEmail              = "acme_digiretail_nonprod@acme.com.vn"
    AccountName               = "acme-digiretail-nonprod"
    ManagedOrganizationalUnit = "DigiRetail"
    SSOUserEmail              = "acme_digiretail_nonprod@acme.com.vn"
    SSOUserFirstName          = "DigiRetail Non-Prod"
    SSOUserLastName           = "Admin"
  }

  account_tags = {
    "account" = "acme-digiretail-nonprod"
  }

  change_management_parameters = {
    change_requested_by = "Acme DevOps Team"
    change_reason       = "Create a new account for workload DigiRetail Non-Prod"
  }

  custom_fields = {
    group = "non-prod"
  }

  account_customizations_name = "digiretail_non_prod"
}
