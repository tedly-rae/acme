locals {
  transit_gateways_arguments = [
    # Transit Gateway
    {
      name            = "acme-ldz-network-tgw-dmz-non-prod"
      description     = "The TGW DMZ shared with several other AWS accounts"
      amazon_side_asn = "64512"

      enable_default_route_table_association = false
      enable_default_route_table_propagation = false
      enable_auto_accept_shared_attachments  = true

      create_tgw_routes             = false
      enable_sg_referencing_support = false

      ram_name       = "acme-ldz-network-ram-tgw-dmz-non-prod"
      ram_principals = [local.shared_services_account_id]

      vpc_attachments = {
        vpc_dmz_non_prod = {
          vpc_id                                          = module.vpcs["acme-ldz-network-vpc-dmz-non-prod"].vpc_id
          subnet_ids                                      = module.vpcs["acme-ldz-network-vpc-dmz-non-prod"].private_subnets
          dns_support                                     = true
          transit_gateway_default_route_table_association = false
          transit_gateway_default_route_table_propagation = false
        },

        vpc_inspection = {
          vpc_id                                          = module.vpcs["acme-ldz-network-vpc-inspection"].vpc_id
          subnet_ids                                      = [module.vpcs["acme-ldz-network-vpc-inspection"].private_subnets[2], module.vpcs["acme-ldz-network-vpc-inspection"].private_subnets[3]]
          dns_support                                     = true
          appliance_mode_support                          = true
          transit_gateway_default_route_table_association = false
          transit_gateway_default_route_table_propagation = false
        }
      }

      tgw_tags = {
        "Name" = "acme-ldz-network-tgw-dmz"
      }

      tgw_vpc_attachment_tags = {}
    }
  ]
}

################################################################################
# Transit Gateway
################################################################################

module "tgws" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-transit-gateway?ref=main"

  for_each = { for record in local.transit_gateways_arguments : record.name => record }

  name            = each.value.name
  description     = each.value.description
  amazon_side_asn = each.value.amazon_side_asn

  enable_default_route_table_association = each.value.enable_default_route_table_association
  enable_default_route_table_propagation = each.value.enable_default_route_table_propagation
  enable_auto_accept_shared_attachments  = each.value.enable_auto_accept_shared_attachments

  enable_sg_referencing_support = each.value.enable_sg_referencing_support
  create_tgw_routes             = each.value.create_tgw_routes

  ram_name       = each.value.ram_name
  ram_principals = each.value.ram_principals

  vpc_attachments         = each.value.vpc_attachments
  tgw_tags                = each.value.tgw_tags
  tgw_vpc_attachment_tags = each.value.tgw_vpc_attachment_tags

  tags = var.defaults.tags
}

################################################################################
# Transit Gateway - VPC Transit Gateway Attachment Tags
################################################################################

locals {
  dmz_tgw_attachment_tags = [
    "acme-ldz-network-vpc-dmz-tgw-attachment",
    "acme-ldz-network-vpc-inspection-tgw-attachment"
  ]
}

resource "aws_ec2_tag" "dmz_non_prod_tgw_attachment_tags" {
  count = length(local.dmz_tgw_attachment_tags)

  resource_id = module.tgws["acme-ldz-network-tgw-dmz-non-prod"].ec2_transit_gateway_vpc_attachment_ids[count.index]
  key         = "Name"
  value       = local.dmz_tgw_attachment_tags[count.index]
}

################################################################################
# Transit Gateway - DMZ Route Table & Routes
################################################################################

resource "aws_ec2_transit_gateway_route_table" "tgw_dmz_route_table" {
  transit_gateway_id = module.tgws["acme-ldz-network-tgw-dmz-non-prod"].ec2_transit_gateway_id

  tags = merge(
    { "Name" = "acme-ldz-network-tgw-dmz-route-table" },
    var.defaults.tags,
  )
}

resource "aws_ec2_transit_gateway_route_table_association" "tgw_dmz_route_table_association" {
  transit_gateway_attachment_id  = module.tgws["acme-ldz-network-tgw-dmz-non-prod"].ec2_transit_gateway_vpc_attachment_ids[0]
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.tgw_dmz_route_table.id
}

locals {
  tgw_dmz_routes = [
    "10.120.0.0/14",
    "10.100.0.0/14",
    "10.110.0.0/14"
  ]
}

resource "aws_ec2_transit_gateway_route" "tgw_dmz_routes" {
  for_each = toset(local.tgw_dmz_routes)

  destination_cidr_block         = each.value
  transit_gateway_attachment_id  = module.tgws["acme-ldz-network-tgw-dmz-non-prod"].ec2_transit_gateway_vpc_attachment_ids[1]
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.tgw_dmz_route_table.id
}

################################################################################
# Transit Gateway - VPC Route Table & Routes
################################################################################

resource "aws_ec2_transit_gateway_route_table" "tgw_vpc_route_table" {
  transit_gateway_id = module.tgws["acme-ldz-network-tgw-dmz-non-prod"].ec2_transit_gateway_id

  tags = merge(
    { "Name" = "acme-ldz-network-tgw-vpc-route-table" },
    var.defaults.tags,
  )
}

resource "aws_ec2_transit_gateway_route" "tgw_vpc_route_01" {
  destination_cidr_block         = "0.0.0.0/0"
  transit_gateway_attachment_id  = module.tgws["acme-ldz-network-tgw-dmz-non-prod"].ec2_transit_gateway_vpc_attachment_ids[1]
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.tgw_vpc_route_table.id
}

resource "aws_ec2_transit_gateway_route" "tgw_vpc_route_02" {
  destination_cidr_block         = "10.140.32.0/20"
  transit_gateway_attachment_id  = module.non_prod_vpn_gateway.vpn_connection_transit_gateway_attachment_id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.tgw_vpc_route_table.id
}

resource "aws_ec2_transit_gateway_route" "tgw_vpc_route_03" {
  destination_cidr_block         = "172.16.80.0/24"
  transit_gateway_attachment_id  = module.non_prod_vpn_gateway.vpn_connection_transit_gateway_attachment_id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.tgw_vpc_route_table.id
}

################################################################################
# Transit Gateway - Inspection Route Table & Routes
################################################################################

resource "aws_ec2_transit_gateway_route_table" "tgw_inspection_route_table" {
  transit_gateway_id = module.tgws["acme-ldz-network-tgw-dmz-non-prod"].ec2_transit_gateway_id

  tags = merge(
    { "Name" = "acme-ldz-network-tgw-inspection-route-table" },
    var.defaults.tags,
  )
}

resource "aws_ec2_transit_gateway_route_table_association" "tgw_inspection_route_table_association" {
  transit_gateway_attachment_id  = module.tgws["acme-ldz-network-tgw-dmz-non-prod"].ec2_transit_gateway_vpc_attachment_ids[1]
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.tgw_inspection_route_table.id
}

resource "aws_ec2_transit_gateway_route" "tgw_inspection_route" {
  destination_cidr_block         = "0.0.0.0/0"
  transit_gateway_attachment_id  = module.tgws["acme-ldz-network-tgw-dmz-non-prod"].ec2_transit_gateway_vpc_attachment_ids[0]
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.tgw_inspection_route_table.id
}

################################################################################
# Transit Gateway - VPN Route Table & Routes
################################################################################

resource "aws_ec2_transit_gateway_route_table" "tgw_vpn_route_table" {
  transit_gateway_id = module.tgws["acme-ldz-network-tgw-dmz-non-prod"].ec2_transit_gateway_id

  tags = merge(
    { "Name" = "acme-ldz-network-tgw-vpn-route-table" },
    var.defaults.tags,
  )
}

resource "aws_ec2_transit_gateway_route_table_association" "tgw_vpn_route_table_association" {
  transit_gateway_attachment_id  = module.non_prod_vpn_gateway.vpn_connection_transit_gateway_attachment_id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.tgw_vpn_route_table.id
}