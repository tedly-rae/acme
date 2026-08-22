module "aft" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-control-tower-account-factory?ref=main"

  # Required variables
  ct_management_account_id    = var.ct_management_account_id
  log_archive_account_id      = var.log_archive_account_id
  audit_account_id            = var.audit_account_id
  aft_management_account_id   = var.aft_management_account_id
  ct_home_region              = var.ct_home_region
  tf_backend_secondary_region = var.tf_backend_secondary_region

  # VCS variables
  vcs_provider                                  = "bitbucket"
  account_request_repo_name                     = "${var.bitbucket_username}/aft-account-request"
  account_provisioning_customizations_repo_name = "${var.bitbucket_username}/aft-account-provisioning-customizations"
  global_customizations_repo_name               = "${var.bitbucket_username}/aft-global-customizations"
  account_customizations_repo_name              = "${var.bitbucket_username}/aft-account-customizations"

  # AFT Feature flags
  aft_feature_cloudtrail_data_events      = false
  aft_feature_enterprise_support          = false
  aft_feature_delete_default_vpcs_enabled = true
}