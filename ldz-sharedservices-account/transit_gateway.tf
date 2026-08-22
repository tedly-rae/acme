################################################################################
# Shared Transit Gateway
################################################################################

data "aws_ec2_transit_gateway" "tgw" {
  filter {
    name   = "options.amazon-side-asn"
    values = ["64512"]
  }
}

locals {
  tgw_tags = merge({ "Name" = "acme-ldz-network-tgw-dmz" }, var.network_account_defaults.tags)
}

resource "aws_ec2_tag" "tgw_tags" {
  for_each = local.tgw_tags

  resource_id = data.aws_ec2_transit_gateway.tgw.id
  key         = each.key
  value       = each.value
}

################################################################################
# Shared Transit Gateway Attachment - AFT VPC
################################################################################

resource "aws_ec2_transit_gateway_vpc_attachment" "aft_vpc_tgw_attachment" {
  subnet_ids         = data.aws_subnets.aft_private_subnets.ids
  transit_gateway_id = data.aws_ec2_transit_gateway.tgw.id
  vpc_id             = data.aws_vpc.aft_management_vpc.id

  tags = merge(
    { "Name" = "acme-ldz-sharedsvc-vpc-aft-tgw-attachment" },
    var.defaults.tags,
  )
}

locals {
  aft_vpc_tgw_attachment_tags = merge({ "Name" = "acme-ldz-sharedsvc-vpc-aft-tgw-attachment" }, var.network_account_defaults.tags)
}

resource "aws_ec2_tag" "aft_vpc_tgw_attachment_tags" {
  provider = aws.network_account
  for_each = local.aft_vpc_tgw_attachment_tags

  resource_id = aws_ec2_transit_gateway_vpc_attachment.aft_vpc_tgw_attachment.id
  key         = each.key
  value       = each.value
}

################################################################################
# Shared Transit Gateway Attachment - Monitoring Prod VPC
################################################################################

# resource "aws_ec2_transit_gateway_vpc_attachment" "monitoring_prod_vpc_tgw_attachment" {
#   subnet_ids         = module.vpcs["acme-ldz-sharedsvc-vpc-monitoring-prod"].private_subnets
#   transit_gateway_id = data.aws_ec2_transit_gateway.tgw.id
#   vpc_id             = module.vpcs["acme-ldz-sharedsvc-vpc-monitoring-prod"].vpc_id

#   tags = merge(
#     { "Name" = "acme-ldz-sharedsvc-vpc-monitoring-prod-tgw-attachment" },
#     var.defaults.tags,
#   )
# }

# locals {
#   monitoring_prod_vpc_tgw_attachment_tags = merge({ "Name" = "acme-ldz-sharedsvc-vpc-monitoring-prod-tgw-attachment" }, var.network_account_defaults.tags)
# }

# resource "aws_ec2_tag" "monitoring_prod_vpc_tgw_attachment" {
#   provider = aws.network_account
#   for_each = local.monitoring_prod_vpc_tgw_attachment_tags

#   resource_id = aws_ec2_transit_gateway_vpc_attachment.monitoring_prod_vpc_tgw_attachment.id
#   key         = each.key
#   value       = each.value
# }

################################################################################
# Shared Transit Gateway Attachment - Monitoring Non-Prod VPC
################################################################################

resource "aws_ec2_transit_gateway_vpc_attachment" "monitoring_non_prod_vpc_tgw_attachment" {
  subnet_ids         = module.vpcs["acme-ldz-sharedsvc-vpc-monitoring-non-prod"].private_subnets
  transit_gateway_id = data.aws_ec2_transit_gateway.tgw.id
  vpc_id             = module.vpcs["acme-ldz-sharedsvc-vpc-monitoring-non-prod"].vpc_id

  tags = merge(
    { "Name" = "acme-ldz-sharedsvc-vpc-monitoring-non-prod-tgw-attachment" },
    var.defaults.tags,
  )
}

locals {
  monitoring_non_prod_vpc_tgw_attachment_tags = merge({ "Name" = "acme-ldz-sharedsvc-vpc-monitoring-non-prod-tgw-attachment" }, var.network_account_defaults.tags)
}

resource "aws_ec2_tag" "monitoring_non_prod_vpc_tgw_attachment" {
  provider = aws.network_account
  for_each = local.monitoring_non_prod_vpc_tgw_attachment_tags

  resource_id = aws_ec2_transit_gateway_vpc_attachment.monitoring_non_prod_vpc_tgw_attachment.id
  key         = each.key
  value       = each.value
}

################################################################################
# Shared Transit Gateway Route Tables - VPC
################################################################################

data "aws_ec2_transit_gateway_route_table" "tgw_vpc_route_table" {
  provider = aws.network_account

  filter {
    name   = "tag:Name"
    values = ["acme-ldz-network-tgw-vpc-route-table"]
  }
}

resource "aws_ec2_transit_gateway_route_table_association" "tgw_vpc_route_table_association_01" {
  provider = aws.network_account

  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.aft_vpc_tgw_attachment.id
  transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.tgw_vpc_route_table.id
}

resource "aws_ec2_transit_gateway_route_table_association" "tgw_vpc_route_table_association_02" {
  provider = aws.network_account

  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.monitoring_non_prod_vpc_tgw_attachment.id
  transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.tgw_vpc_route_table.id
}

# resource "aws_ec2_transit_gateway_route_table_association" "tgw_vpc_route_table_association_03" {
#   provider = aws.network_account

#   transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.monitoring_prod_vpc_tgw_attachment.id
#   transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.tgw_vpc_route_table.id
# }

resource "aws_ec2_transit_gateway_route" "tgw_vpc_route_01" {
  provider = aws.network_account

  destination_cidr_block         = "10.120.0.0/23"
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.aft_vpc_tgw_attachment.id
  transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.tgw_vpc_route_table.id
}

# resource "aws_ec2_transit_gateway_route" "tgw_vpc_route_02" {
#   provider = aws.network_account

#   destination_cidr_block         = "10.120.2.0/23"
#   transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.monitoring_prod_vpc_tgw_attachment.id
#   transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.tgw_vpc_route_table.id
# }

resource "aws_ec2_transit_gateway_route" "tgw_vpc_route_03" {
  provider = aws.network_account

  destination_cidr_block         = "10.120.4.0/23"
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.monitoring_non_prod_vpc_tgw_attachment.id
  transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.tgw_vpc_route_table.id
}

################################################################################
# Shared Transit Gateway Route Tables - Inspection
################################################################################

data "aws_ec2_transit_gateway_route_table" "tgw_inspection_route_table" {
  provider = aws.network_account

  filter {
    name   = "tag:Name"
    values = ["acme-ldz-network-tgw-inspection-route-table"]
  }
}

resource "aws_ec2_transit_gateway_route" "tgw_inspection_route_01" {
  provider = aws.network_account

  destination_cidr_block         = "10.120.0.0/23"
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.aft_vpc_tgw_attachment.id
  transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.tgw_inspection_route_table.id
}

# resource "aws_ec2_transit_gateway_route" "tgw_inspection_route_02" {
#   provider = aws.network_account

#   destination_cidr_block         = "10.120.2.0/23"
#   transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.monitoring_prod_vpc_tgw_attachment.id
#   transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.tgw_inspection_route_table.id
# }

resource "aws_ec2_transit_gateway_route" "tgw_inspection_route_03" {
  provider = aws.network_account

  destination_cidr_block         = "10.120.4.0/23"
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.monitoring_non_prod_vpc_tgw_attachment.id
  transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.tgw_inspection_route_table.id
}

################################################################################
# Shared Transit Gateway Route Tables - VPN
################################################################################

data "aws_ec2_transit_gateway_route_table" "tgw_vpn_route_table" {
  provider = aws.network_account

  filter {
    name   = "tag:Name"
    values = ["acme-ldz-network-tgw-vpn-route-table"]
  }
}

resource "aws_ec2_transit_gateway_route" "tgw_vpn_route_01" {
  provider = aws.network_account

  destination_cidr_block         = "10.120.0.0/23"
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.aft_vpc_tgw_attachment.id
  transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.tgw_vpn_route_table.id
}

# resource "aws_ec2_transit_gateway_route" "tgw_vpn_route_02" {
#   provider = aws.network_account

#   destination_cidr_block         = "10.120.2.0/23"
#   transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.monitoring_prod_vpc_tgw_attachment.id
#   transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.tgw_vpn_route_table.id
# }

resource "aws_ec2_transit_gateway_route" "tgw_vpn_route_03" {
  provider = aws.network_account

  destination_cidr_block         = "10.120.4.0/23"
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.monitoring_non_prod_vpc_tgw_attachment.id
  transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.tgw_vpn_route_table.id
}