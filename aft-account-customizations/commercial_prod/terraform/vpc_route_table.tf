################################################################################
# Private Route Table Tags
################################################################################

locals {
  private_route_table_tags = [
    "acme-ldz-${local.prefix}-web-route-table-01",
    "acme-ldz-${local.prefix}-web-route-table-02",
    "acme-ldz-${local.prefix}-app-route-table-01",
    "acme-ldz-${local.prefix}-app-route-table-02",
    "acme-ldz-${local.prefix}-tgw-route-table-01",
    "acme-ldz-${local.prefix}-tgw-route-table-02"
  ]
  db_route_table_tags = [
    "acme-ldz-${local.prefix}-db-route-table-01",
    "acme-ldz-${local.prefix}-db-route-table-02"
  ]
  private_route_table_ids = module.vpc.private_route_table_ids
  db_route_table_ids      = module.vpc.database_route_table_ids
}

resource "aws_ec2_tag" "private_route_table_tags" {
  provider = aws.current_account
  count    = length(local.private_route_table_tags)

  resource_id = module.vpc.private_route_table_ids[count.index]
  key         = "Name"
  value       = local.private_route_table_tags[count.index]
}

################################################################################
# Private Route Table & IPv4 Routes
################################################################################

resource "aws_route" "private_route_tables_route" {
  provider = aws.current_account
  count    = length(local.private_route_table_ids)

  route_table_id         = local.private_route_table_ids[count.index]
  destination_cidr_block = "0.0.0.0/0"
  transit_gateway_id     = data.aws_ec2_transit_gateway._.id
}

################################################################################
# Database Route Table Tags
################################################################################

resource "aws_ec2_tag" "db_route_table_tags" {
  provider = aws.current_account
  count    = length(local.db_route_table_tags)

  resource_id = module.vpc.database_route_table_ids[count.index]
  key         = "Name"
  value       = local.db_route_table_tags[count.index]
}

################################################################################
# Database Route Table & IPv4 Routes
################################################################################

resource "aws_route" "db_route_tables_route" {
  provider = aws.current_account
  count    = length(local.db_route_table_ids)

  route_table_id         = local.db_route_table_ids[count.index]
  destination_cidr_block = "0.0.0.0/0"
  transit_gateway_id     = data.aws_ec2_transit_gateway._.id
}
