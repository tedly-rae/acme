data "aws_organizations_organization" "acme" {}

data "aws_organizations_organizational_units" "organizational_units" {
  parent_id = data.aws_organizations_organization.acme.roots[0].id
}