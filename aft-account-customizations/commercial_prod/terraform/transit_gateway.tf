################################################################################
# Resource Access Manager
################################################################################

data "aws_ram_resource_share" "_" {
  provider = aws.network_account

  resource_owner = "SELF"
  name           = "acme-ldz-network-ram-tgw-dmz-non-prod"
}

resource "aws_ram_principal_association" "_" {
  provider   = aws.network_account
  depends_on = [data.aws_ram_resource_share._]

  principal          = local.account_id
  resource_share_arn = data.aws_ram_resource_share._.arn

  lifecycle {
    ignore_changes = [principal]
  }
}

################################################################################
# Shared Transit Gateway
################################################################################

resource "time_sleep" "wait_5_seconds" {
  depends_on      = [aws_ram_principal_association._]
  create_duration = "5s"
}

data "aws_ec2_transit_gateway" "_" {
  provider   = aws.current_account
  depends_on = [time_sleep.wait_5_seconds]

  filter {
    name   = "options.amazon-side-asn"
    values = ["64512"]
  }
}

locals {
  tgw_tags = merge({ "Name" = "acme-ldz-network-tgw-dmz" }, var.network_account_defaults.tags)
}

resource "aws_ec2_tag" "_" {
  provider = aws.current_account
  for_each = local.tgw_tags

  resource_id = data.aws_ec2_transit_gateway._.id
  key         = each.key
  value       = each.value
}

################################################################################
# Shared Transit Gateway Attachment
################################################################################
resource "aws_ec2_transit_gateway_vpc_attachment" "_" {
  provider   = aws.current_account
  depends_on = [data.aws_ec2_transit_gateway._]

  subnet_ids         = [module.vpc.private_subnets[4], module.vpc.private_subnets[5]]
  transit_gateway_id = data.aws_ec2_transit_gateway._.id
  vpc_id             = module.vpc.vpc_id

  tags = merge(
    { "Name" = "acme-ldz-${local.workload_name}-vpc-${local.workload_env}-tgw-attachment" },
    var.defaults.tags,
  )
}

locals {
  vpc_tgw_attachment_tags = merge({ "Name" = "acme-ldz-${local.workload_name}-vpc-${local.workload_env}-tgw-attachment" }, var.network_account_defaults.tags)
}

resource "aws_ec2_tag" "vpc_tgw_attachment_tags" {
  provider = aws.network_account
  for_each = local.vpc_tgw_attachment_tags

  resource_id = aws_ec2_transit_gateway_vpc_attachment._.id
  key         = each.key
  value       = each.value
}

################################################################################
# Shared Transit Gateway Route Table Association & Routes
################################################################################

data "aws_ec2_transit_gateway_vpc_attachment" "_" {
  provider   = aws.network_account
  depends_on = [aws_ec2_transit_gateway_vpc_attachment._]

  id = aws_ec2_transit_gateway_vpc_attachment._.id
}

data "aws_ec2_transit_gateway_route_table" "_" {
  provider = aws.network_account

  filter {
    name   = "tag:Name"
    values = ["acme-ldz-network-tgw-vpc-route-table"]
  }
}

resource "aws_ec2_transit_gateway_route_table_association" "_" {
  provider = aws.network_account

  transit_gateway_attachment_id  = data.aws_ec2_transit_gateway_vpc_attachment._.id
  transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table._.id
}

resource "aws_ec2_transit_gateway_route" "tgw_vpc_route" {
  provider = aws.network_account

  destination_cidr_block         = local.vpc_cidr
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment._.id
  transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table._.id
}

data "aws_ec2_transit_gateway_route_table" "tgw_inspection_route_table" {
  provider = aws.network_account

  filter {
    name   = "tag:Name"
    values = ["acme-ldz-network-tgw-inspection-route-table"]
  }
}

resource "aws_ec2_transit_gateway_route" "tgw_inspection_route" {
  provider = aws.network_account

  destination_cidr_block         = local.vpc_cidr
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment._.id
  transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.tgw_inspection_route_table.id
}

data "aws_ec2_transit_gateway_route_table" "tgw_vpn_route_table" {
  provider = aws.network_account

  filter {
    name   = "tag:Name"
    values = ["acme-ldz-network-tgw-vpn-route-table"]
  }
}

resource "aws_ec2_transit_gateway_route" "tgw_vpn_route" {
  provider = aws.network_account

  destination_cidr_block         = local.vpc_cidr
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment._.id
  transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.tgw_vpn_route_table.id
}
