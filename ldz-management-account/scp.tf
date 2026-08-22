################################################################################
# Service Control Policy - Baseline
################################################################################

locals {
  scp_name = "acme-ldz-management-baseline-scp"
  scp_desc = "The baseline SCP for Config, GuardDuty, CloudTrail, Macie, Access Analyzer, Security Hub, S3, Billing, MarketPlace to apply to Core OUs"

  ou_ids = [
    for name in var.ou_names :
    data.aws_organizations_organizational_units.organizational_units.children[index(
      data.aws_organizations_organizational_units.organizational_units.children[*].name,
      name
    )].id
  ]
}

module "baseline_scp" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-service-control-policy?ref=main"

  for_each = fileset(path.root, "policies/baseline-merge/baseline_scp.json")

  scp_name  = local.scp_name
  scp_desc  = local.scp_desc
  json_file = each.value
  ou_list   = local.ou_ids

  tags = var.defaults.tags
}