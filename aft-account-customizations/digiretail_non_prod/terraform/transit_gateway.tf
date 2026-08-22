################################################################################
# Resource Access Manager
################################################################################

data "aws_ram_resource_share" "tgw_non_prod_resource_share" {
  provider = aws.network_account

  resource_owner = "SELF"
  name           = "acme-ldz-network-ram-tgw-dmz-non-prod"
}

resource "aws_ram_principal_association" "tgw_non_prod_principal_association" {
  provider   = aws.network_account
  depends_on = [data.aws_ram_resource_share.tgw_non_prod_resource_share]

  principal          = local.digiretail_non_prod_account_id
  resource_share_arn = data.aws_ram_resource_share.tgw_non_prod_resource_share.arn

  lifecycle {
    ignore_changes = [principal]
  }
}

################################################################################
# Shared Transit Gateway
################################################################################

resource "time_sleep" "wait_5_seconds" {
  depends_on      = [aws_ram_principal_association.tgw_non_prod_principal_association]
  create_duration = "5s"
}

data "aws_ec2_transit_gateway" "tgw_non_prod" {
  provider   = aws.digiretail_non_prod_account
  depends_on = [time_sleep.wait_5_seconds]

  filter {
    name   = "options.amazon-side-asn"
    values = ["64512"]
  }
}

locals {
  tgw_non_prod_tags = merge({ "Name" = "acme-ldz-network-tgw-dmz" }, var.network_account_defaults.tags)
}

resource "aws_ec2_tag" "tgw_non_prod_tag" {
  provider = aws.digiretail_non_prod_account
  for_each = local.tgw_non_prod_tags

  resource_id = data.aws_ec2_transit_gateway.tgw_non_prod.id
  key         = each.key
  value       = each.value
}

################################################################################
# Shared Transit Gateway Attachment
################################################################################

resource "aws_ec2_transit_gateway_vpc_attachment" "digiretail_non_prod_vpc_tgw_attachment" {
  provider   = aws.digiretail_non_prod_account
  depends_on = [data.aws_ec2_transit_gateway.tgw_non_prod]

  subnet_ids         = [module.digiretail_non_prod_vpc.private_subnets[4], module.digiretail_non_prod_vpc.private_subnets[5]]
  transit_gateway_id = data.aws_ec2_transit_gateway.tgw_non_prod.id
  vpc_id             = module.digiretail_non_prod_vpc.vpc_id

  tags = merge(
    { "Name" = "acme-ldz-digiretail-vpc-non-prod-tgw-attachment" },
    var.defaults.tags,
  )
}

locals {
  digiretail_non_prod_vpc_tgw_attachment_tags = merge({ "Name" = "acme-ldz-digiretail-vpc-non-prod-tgw-attachment" }, var.network_account_defaults.tags)
}

resource "aws_ec2_tag" "digiretail_non_prod_vpc_tgw_attachment_tag" {
  provider = aws.network_account
  for_each = local.digiretail_non_prod_vpc_tgw_attachment_tags

  resource_id = aws_ec2_transit_gateway_vpc_attachment.digiretail_non_prod_vpc_tgw_attachment.id
  key         = each.key
  value       = each.value
}

################################################################################
# Shared Transit Gateway Route Table Association & Routes
################################################################################

data "aws_ec2_transit_gateway_vpc_attachment" "digiretail_non_prod_vpc_tgw_attachment" {
  provider   = aws.network_account
  depends_on = [aws_ec2_transit_gateway_vpc_attachment.digiretail_non_prod_vpc_tgw_attachment]

  id = aws_ec2_transit_gateway_vpc_attachment.digiretail_non_prod_vpc_tgw_attachment.id
}

data "aws_ec2_transit_gateway_route_table" "tgw_vpc_non_prod_route_table" {
  provider = aws.network_account

  filter {
    name   = "tag:Name"
    values = ["acme-ldz-network-tgw-vpc-route-table"]
  }
}

resource "aws_ec2_transit_gateway_route_table_association" "tgw_vpc_non_prod_route_table_association" {
  provider = aws.network_account

  transit_gateway_attachment_id  = data.aws_ec2_transit_gateway_vpc_attachment.digiretail_non_prod_vpc_tgw_attachment.id
  transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.tgw_vpc_non_prod_route_table.id
}

resource "aws_ec2_transit_gateway_route" "tgw_vpc_non_prod_route" {
  provider = aws.network_account

  destination_cidr_block         = "10.110.16.0/20"
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.digiretail_non_prod_vpc_tgw_attachment.id
  transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.tgw_vpc_non_prod_route_table.id
}

data "aws_ec2_transit_gateway_route_table" "tgw_inspection_non_prod_route_table" {
  provider = aws.network_account

  filter {
    name   = "tag:Name"
    values = ["acme-ldz-network-tgw-inspection-route-table"]
  }
}

resource "aws_ec2_transit_gateway_route" "tgw_inspection_non_prod_route" {
  provider = aws.network_account

  destination_cidr_block         = "10.110.16.0/20"
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.digiretail_non_prod_vpc_tgw_attachment.id
  transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.tgw_inspection_non_prod_route_table.id
}

data "aws_ec2_transit_gateway_route_table" "tgw_vpn_non_prod_route_table" {
  provider = aws.network_account

  filter {
    name   = "tag:Name"
    values = ["acme-ldz-network-tgw-vpn-route-table"]
  }
}

resource "aws_ec2_transit_gateway_route" "tgw_vpn_non_prod_route" {
  provider = aws.network_account

  destination_cidr_block         = "10.110.16.0/20"
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.digiretail_non_prod_vpc_tgw_attachment.id
  transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.tgw_vpn_non_prod_route_table.id
}