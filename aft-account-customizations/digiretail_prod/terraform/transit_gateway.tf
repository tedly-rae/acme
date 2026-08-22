################################################################################
# Resource Access Manager
################################################################################

data "aws_ram_resource_share" "tgw_prod_resource_share" {
  provider = aws.network_account

  resource_owner = "SELF"
  name           = "acme-ldz-network-ram-tgw-dmz-non-prod"
}

resource "aws_ram_principal_association" "tgw_prod_principal_association" {
  provider   = aws.network_account
  depends_on = [data.aws_ram_resource_share.tgw_prod_resource_share]

  principal          = local.digiretail_prod_account_id
  resource_share_arn = data.aws_ram_resource_share.tgw_prod_resource_share.arn

  lifecycle {
    ignore_changes = [principal]
  }
}

################################################################################
# Shared Transit Gateway
################################################################################

resource "time_sleep" "wait_5_seconds" {
  depends_on      = [aws_ram_principal_association.tgw_prod_principal_association]
  create_duration = "5s"
}

data "aws_ec2_transit_gateway" "tgw_prod" {
  provider   = aws.digiretail_prod_account
  depends_on = [time_sleep.wait_5_seconds]

  filter {
    name   = "options.amazon-side-asn"
    values = ["64512"]
  }
}

locals {
  tgw_prod_tags = merge({ "Name" = "acme-ldz-network-tgw-dmz" }, var.network_account_defaults.tags)
}

resource "aws_ec2_tag" "tgw_prod_tag" {
  provider = aws.digiretail_prod_account
  for_each = local.tgw_prod_tags

  resource_id = data.aws_ec2_transit_gateway.tgw_prod.id
  key         = each.key
  value       = each.value
}

################################################################################
# Shared Transit Gateway Attachment
################################################################################

resource "aws_ec2_transit_gateway_vpc_attachment" "digiretail_prod_vpc_tgw_attachment" {
  provider   = aws.digiretail_prod_account
  depends_on = [data.aws_ec2_transit_gateway.tgw_prod]

  subnet_ids         = [module.digiretail_prod_vpc.private_subnets[4], module.digiretail_prod_vpc.private_subnets[5]]
  transit_gateway_id = data.aws_ec2_transit_gateway.tgw_prod.id
  vpc_id             = module.digiretail_prod_vpc.vpc_id

  tags = merge(
    { "Name" = "acme-ldz-digiretail-vpc-prod-tgw-attachment" },
    var.defaults.tags,
  )
}

locals {
  digiretail_prod_vpc_tgw_attachment_tags = merge({ "Name" = "acme-ldz-digiretail-vpc-prod-tgw-attachment" }, var.network_account_defaults.tags)
}

resource "aws_ec2_tag" "digiretail_prod_vpc_tgw_attachment_tag" {
  provider = aws.network_account
  for_each = local.digiretail_prod_vpc_tgw_attachment_tags

  resource_id = aws_ec2_transit_gateway_vpc_attachment.digiretail_prod_vpc_tgw_attachment.id
  key         = each.key
  value       = each.value
}

################################################################################
# Shared Transit Gateway Route Table Association & Routes
################################################################################

data "aws_ec2_transit_gateway_vpc_attachment" "digiretail_prod_vpc_tgw_attachment" {
  provider   = aws.network_account
  depends_on = [aws_ec2_transit_gateway_vpc_attachment.digiretail_prod_vpc_tgw_attachment]

  id = aws_ec2_transit_gateway_vpc_attachment.digiretail_prod_vpc_tgw_attachment.id
}

data "aws_ec2_transit_gateway_route_table" "tgw_vpc_prod_route_table" {
  provider = aws.network_account

  filter {
    name   = "tag:Name"
    values = ["acme-ldz-network-tgw-vpc-route-table"]
  }
}

resource "aws_ec2_transit_gateway_route_table_association" "tgw_vpc_prod_route_table_association" {
  provider = aws.network_account

  transit_gateway_attachment_id  = data.aws_ec2_transit_gateway_vpc_attachment.digiretail_prod_vpc_tgw_attachment.id
  transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.tgw_vpc_prod_route_table.id
}

resource "aws_ec2_transit_gateway_route" "tgw_vpc_prod_route" {
  provider = aws.network_account

  destination_cidr_block         = "10.100.32.0/20"
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.digiretail_prod_vpc_tgw_attachment.id
  transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.tgw_vpc_prod_route_table.id
}

data "aws_ec2_transit_gateway_route_table" "tgw_inspection_prod_route_table" {
  provider = aws.network_account

  filter {
    name   = "tag:Name"
    values = ["acme-ldz-network-tgw-inspection-route-table"]
  }
}

resource "aws_ec2_transit_gateway_route" "tgw_inspection_prod_route" {
  provider = aws.network_account

  destination_cidr_block         = "10.100.32.0/20"
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.digiretail_prod_vpc_tgw_attachment.id
  transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.tgw_inspection_prod_route_table.id
}

data "aws_ec2_transit_gateway_route_table" "tgw_vpn_prod_route_table" {
  provider = aws.network_account

  filter {
    name   = "tag:Name"
    values = ["acme-ldz-network-tgw-vpn-route-table"]
  }
}

resource "aws_ec2_transit_gateway_route" "tgw_vpn_prod_route" {
  provider = aws.network_account

  destination_cidr_block         = "10.100.32.0/20"
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.digiretail_prod_vpc_tgw_attachment.id
  transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.tgw_vpn_prod_route_table.id
}

################################################################################
# Resource Access Manager - DR
################################################################################

data "aws_ram_resource_share" "tgw_dr_resource_share" {
  count    = var.enable_dr ? 1 : 0
  provider = aws.dr_network_account

  resource_owner = "SELF"
  name           = "acme-ldz-network-ram-tgw-dmz-dr"
}

resource "aws_ram_principal_association" "tgw_dr_principal_association" {
  count      = var.enable_dr ? 1 : 0
  provider   = aws.dr_network_account
  depends_on = [data.aws_ram_resource_share.tgw_dr_resource_share]

  principal          = local.digiretail_prod_account_id
  resource_share_arn = data.aws_ram_resource_share.tgw_dr_resource_share[0].arn

  lifecycle {
    ignore_changes = [principal]
  }
}

################################################################################
# Shared DR Transit Gateway
################################################################################

resource "time_sleep" "wait_5_seconds_dr" {
  count           = var.enable_dr ? 1 : 0
  depends_on      = [aws_ram_principal_association.tgw_dr_principal_association]
  create_duration = "5s"
}

data "aws_ec2_transit_gateway" "tgw_dr" {
  count      = var.enable_dr ? 1 : 0
  provider   = aws.digiretail_dr_account
  depends_on = [time_sleep.wait_5_seconds_dr]

  filter {
    name   = "options.amazon-side-asn"
    values = ["64514"]
  }
}

locals {
  tgw_dr_tags = merge({ "Name" = "acme-ldz-network-tgw-dmz-dr" }, var.dr_network_account_defaults.tags)
}

resource "aws_ec2_tag" "tgw_dr_tag" {
  provider = aws.digiretail_dr_account
  for_each = local.tgw_dr_tags

  resource_id = data.aws_ec2_transit_gateway.tgw_dr[0].id
  key         = each.key
  value       = each.value
}

################################################################################
# Shared DR Transit Gateway Attachment
################################################################################

resource "aws_ec2_transit_gateway_vpc_attachment" "digiretail_dr_vpc_tgw_attachment" {
  count      = var.enable_dr ? 1 : 0
  provider   = aws.digiretail_dr_account
  depends_on = [data.aws_ec2_transit_gateway.tgw_dr]

  subnet_ids         = [module.digiretail_dr_vpc[0].private_subnets[4], module.digiretail_dr_vpc[0].private_subnets[5]]
  transit_gateway_id = data.aws_ec2_transit_gateway.tgw_dr[0].id
  vpc_id             = module.digiretail_dr_vpc[0].vpc_id

  tags = merge(
    { "Name" = "acme-ldz-digiretail-vpc-dr-tgw-attachment" },
    var.dr_defaults.tags,
  )
}

locals {
  digiretail_dr_vpc_tgw_attachment_tags = merge({ "Name" = "acme-ldz-digiretail-vpc-dr-tgw-attachment" }, var.dr_network_account_defaults.tags)
}

resource "aws_ec2_tag" "digiretail_dr_vpc_tgw_attachment_tag" {
  provider = aws.dr_network_account
  for_each = local.digiretail_dr_vpc_tgw_attachment_tags

  resource_id = aws_ec2_transit_gateway_vpc_attachment.digiretail_dr_vpc_tgw_attachment[0].id
  key         = each.key
  value       = each.value
}

################################################################################
# Shared DR Transit Gateway Route Table Association & Routes
################################################################################

data "aws_ec2_transit_gateway_vpc_attachment" "digiretail_dr_vpc_tgw_attachment" {
  count      = var.enable_dr ? 1 : 0
  provider   = aws.dr_network_account
  depends_on = [aws_ec2_transit_gateway_vpc_attachment.digiretail_dr_vpc_tgw_attachment]

  id = aws_ec2_transit_gateway_vpc_attachment.digiretail_dr_vpc_tgw_attachment[0].id
}

data "aws_ec2_transit_gateway_route_table" "tgw_vpc_dr_route_table" {
  count    = var.enable_dr ? 1 : 0
  provider = aws.dr_network_account

  filter {
    name   = "tag:Name"
    values = ["acme-ldz-network-tgw-vpc-dr-route-table"]
  }
}

resource "aws_ec2_transit_gateway_route_table_association" "tgw_vpc_dr_route_table_association" {
  count    = var.enable_dr ? 1 : 0
  provider = aws.dr_network_account

  transit_gateway_attachment_id  = data.aws_ec2_transit_gateway_vpc_attachment.digiretail_dr_vpc_tgw_attachment[0].id
  transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.tgw_vpc_dr_route_table[0].id
}

resource "aws_ec2_transit_gateway_route" "tgw_vpc_dr_route" {
  count    = var.enable_dr ? 1 : 0
  provider = aws.dr_network_account

  destination_cidr_block         = "10.100.48.0/20"
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.digiretail_dr_vpc_tgw_attachment[0].id
  transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.tgw_vpc_dr_route_table[0].id
}

data "aws_ec2_transit_gateway_route_table" "tgw_inspection_dr_route_table" {
  count    = var.enable_dr ? 1 : 0
  provider = aws.dr_network_account

  filter {
    name   = "tag:Name"
    values = ["acme-ldz-network-tgw-inspection-dr-route-table"]
  }
}

resource "aws_ec2_transit_gateway_route" "tgw_inspection_dr_route" {
  provider = aws.dr_network_account

  destination_cidr_block         = "10.100.48.0/20"
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.digiretail_dr_vpc_tgw_attachment[0].id
  transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.tgw_inspection_dr_route_table[0].id
}

data "aws_ec2_transit_gateway_route_table" "tgw_vpn_dr_route_table" {
  count    = var.enable_dr ? 1 : 0
  provider = aws.dr_network_account

  filter {
    name   = "tag:Name"
    values = ["acme-ldz-network-tgw-vpn-dr-route-table"]
  }
}

resource "aws_ec2_transit_gateway_route" "tgw_vpn_dr_route" {
  count    = var.enable_dr ? 1 : 0
  provider = aws.dr_network_account

  destination_cidr_block         = "10.100.48.0/20"
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.digiretail_dr_vpc_tgw_attachment[0].id
  transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.tgw_vpn_dr_route_table[0].id
}