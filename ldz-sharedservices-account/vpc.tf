data "aws_vpc" "aft_management_vpc" {
  filter {
    name   = "tag:Name"
    values = ["aft-management-vpc"]
  }
}

data "aws_subnets" "aft_private_subnets" {
  filter {
    name   = "tag:Name"
    values = ["aft-vpc-private*"]
  }
}

data "aws_route_tables" "aft_private_route_tables" {
  vpc_id = data.aws_vpc.aft_management_vpc.id

  filter {
    name   = "tag:Name"
    values = ["aft-vpc-private-subnet*"]
  }
}

data "aws_route_tables" "aft_public_route_table" {
  vpc_id = data.aws_vpc.aft_management_vpc.id

  filter {
    name   = "tag:Name"
    values = ["aft-vpc-public-subnet*"]
  }
}

################################################################################
# Virtual Private Cloud
################################################################################

locals {
  vpcs_arguments = flatten([
    for vpc in var.vpcs :
    {
      name : vpc.name
      cidr : vpc.cidr
      azs : vpc.azs
      vpc_tags : try(merge(var.defaults.tags, vpc.vpc_tags), {})

      create_igw : try(vpc.create_igw, false)

      private_subnets : try(vpc.private_subnets, [])
      private_subnet_names : try(vpc.private_subnet_names, [])
      private_subnet_tags : try(merge(var.defaults.tags, vpc.private_subnet_tags), {})
      private_route_table_tags : try(merge(var.defaults.tags, vpc.private_route_table_tags), {})
    }
  ])
}

module "vpcs" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-vpc?ref=main"

  for_each = { for record in local.vpcs_arguments : record.name => record }

  name     = each.value.name
  cidr     = each.value.cidr
  azs      = each.value.azs
  vpc_tags = each.value.vpc_tags

  create_igw = each.value.create_igw

  private_subnets          = each.value.private_subnets
  private_subnet_names     = each.value.private_subnet_names
  private_subnet_tags      = each.value.private_subnet_tags
  private_route_table_tags = each.value.private_route_table_tags

  tags = var.defaults.tags
}