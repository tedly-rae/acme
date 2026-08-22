################################################################################
# Private Route Table Tags
################################################################################

locals {
  digio_non_prod_private_route_table_tags = [
    "acme-ldz-digio-non-prod-web-route-table-01",
    "acme-ldz-digio-non-prod-web-route-table-02",
    "acme-ldz-digio-non-prod-app-route-table-01",
    "acme-ldz-digio-non-prod-app-route-table-02",
    "acme-ldz-digio-non-prod-tgw-route-table-01",
    "acme-ldz-digio-non-prod-tgw-route-table-02"
  ]
}

resource "aws_ec2_tag" "digio_non_prod_private_route_table_tags" {
  provider = aws.digio_non_prod_account
  count    = length(local.digio_non_prod_private_route_table_tags)

  resource_id = module.digio_non_prod_vpc.private_route_table_ids[count.index]
  key         = "Name"
  value       = local.digio_non_prod_private_route_table_tags[count.index]
}

################################################################################
# Private Route Table & IPv4 Routes
################################################################################

locals {
  private_route_table_ids = module.digio_non_prod_vpc.private_route_table_ids
}

resource "aws_route" "digio_non_prod_private_route_tables_route" {
  provider = aws.digio_non_prod_account
  count    = length(local.private_route_table_ids)

  route_table_id         = local.private_route_table_ids[count.index]
  destination_cidr_block = "0.0.0.0/0"
  transit_gateway_id     = data.aws_ec2_transit_gateway.tgw_non_prod.id
}

################################################################################
# Database Route Table Tags
################################################################################

locals {
  digio_non_prod_db_route_table_tags = [
    "acme-ldz-digio-non-prod-db-route-table-01",
    "acme-ldz-digio-non-prod-db-route-table-02"
  ]
}

resource "aws_ec2_tag" "digio_non_prod_db_route_table_tags" {
  provider = aws.digio_non_prod_account
  count    = length(local.digio_non_prod_db_route_table_tags)

  resource_id = module.digio_non_prod_vpc.database_route_table_ids[count.index]
  key         = "Name"
  value       = local.digio_non_prod_db_route_table_tags[count.index]
}

################################################################################
# Database Route Table & IPv4 Routes
################################################################################

locals {
  db_route_table_ids = module.digio_non_prod_vpc.database_route_table_ids
}

resource "aws_route" "digio_non_prod_db_route_tables_route" {
  provider = aws.digio_non_prod_account
  count    = length(local.db_route_table_ids)

  route_table_id         = local.db_route_table_ids[count.index]
  destination_cidr_block = "0.0.0.0/0"
  transit_gateway_id     = data.aws_ec2_transit_gateway.tgw_non_prod.id
}