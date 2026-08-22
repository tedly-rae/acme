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
      enable_nat_gateway : try(vpc.enable_nat_gateway, false)
      single_nat_gateway : try(vpc.single_nat_gateway, false)
      one_nat_gateway_per_az : try(vpc.one_nat_gateway_per_az, false)

      public_subnets : try(vpc.public_subnets, [])
      public_subnet_names : try(vpc.public_subnet_names, [])
      public_subnet_tags : try(merge(var.defaults.tags, vpc.public_subnet_tags), {})
      public_route_table_tags : try(merge(var.defaults.tags, vpc.public_route_table_tags), {})

      private_subnets : try(vpc.private_subnets, [])
      private_subnet_names : try(vpc.private_subnet_names, [])
      private_subnet_tags : try(merge(var.defaults.tags, vpc.private_subnet_tags), {})
      private_route_table_tags : try(merge(var.defaults.tags, vpc.private_route_table_tags), {})

      igw_tags : try(merge(var.defaults.tags, vpc.igw_tags), {})
      nat_eip_tags : try(merge(var.defaults.tags, vpc.nat_eip_tags), {})
      nat_gateway_tags : try(merge(var.defaults.tags, vpc.nat_gateway_tags), {})

      customer_gateways : try(vpc.customer_gateways, {})
      customer_gateway_tags : try(merge(var.defaults.tags, vpc.customer_gateway_tags), {})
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

  create_igw             = each.value.create_igw
  enable_nat_gateway     = each.value.enable_nat_gateway
  single_nat_gateway     = each.value.single_nat_gateway
  one_nat_gateway_per_az = each.value.one_nat_gateway_per_az

  public_subnets          = each.value.public_subnets
  public_subnet_names     = each.value.public_subnet_names
  public_subnet_tags      = each.value.public_subnet_tags
  public_route_table_tags = each.value.public_route_table_tags

  private_subnets          = each.value.private_subnets
  private_subnet_names     = each.value.private_subnet_names
  private_subnet_tags      = each.value.private_subnet_tags
  private_route_table_tags = each.value.private_route_table_tags

  igw_tags         = each.value.igw_tags
  nat_eip_tags     = each.value.nat_eip_tags
  nat_gateway_tags = each.value.nat_gateway_tags

  customer_gateways     = each.value.customer_gateways
  customer_gateway_tags = each.value.customer_gateway_tags

  tags = var.defaults.tags
}

################################################################################
# DMZ VPC - Elastic IP & Nat Gateway Tags
################################################################################

locals {
  dmz_nat_eip_tags = [
    "acme-ldz-network-natgw-eip-dmz-01",
    "acme-ldz-network-natgw-eip-dmz-02"
  ]

  dmz_nat_gateway_tags = [
    "acme-ldz-network-natgw-dmz-01",
    "acme-ldz-network-natgw-dmz-02"
  ]
}

resource "aws_ec2_tag" "dmz_nat_eip_tags" {
  count = length(local.dmz_nat_eip_tags)

  resource_id = module.vpcs["acme-ldz-network-vpc-dmz-non-prod"].nat_ids[count.index]
  key         = "Name"
  value       = local.dmz_nat_eip_tags[count.index]
}

resource "aws_ec2_tag" "dmz_nat_gateway_tags" {
  count = length(local.dmz_nat_gateway_tags)

  resource_id = module.vpcs["acme-ldz-network-vpc-dmz-non-prod"].natgw_ids[count.index]
  key         = "Name"
  value       = local.dmz_nat_gateway_tags[count.index]
}