module "digio_non_prod" {
  source = "./modules/aft-account-request"

  control_tower_parameters = {
    AccountEmail              = "acme_digio_nonprod@acme.com.vn"
    AccountName               = "acme-digio-nonprod"
    ManagedOrganizationalUnit = "DigiO"
    SSOUserEmail              = "acme_digio_nonprod@acme.com.vn"
    SSOUserFirstName          = "DigiO Non-Prod"
    SSOUserLastName           = "Admin"
  }

  account_tags = {
    "account" = "acme-digio-nonprod"
  }

  change_management_parameters = {
    change_requested_by = "Acme DevOps Team"
    change_reason       = "Create a new account for workload DigiO Non-Prod"
  }

  custom_fields = {
    group = "non-prod"
  }

  account_customizations_name = "digio_non_prod"
}
