################################################################################
# Private Route Table Tags
################################################################################

locals {
  digifact_non_prod_private_route_table_tags = [
    "acme-ldz-digifact-non-prod-web-route-table-01",
    "acme-ldz-digifact-non-prod-web-route-table-02",
    "acme-ldz-digifact-non-prod-app-route-table-01",
    "acme-ldz-digifact-non-prod-app-route-table-02",
    "acme-ldz-digifact-non-prod-tgw-route-table-01",
    "acme-ldz-digifact-non-prod-tgw-route-table-02"
  ]
}

resource "aws_ec2_tag" "digifact_non_prod_private_route_table_tags" {
  provider = aws.digifact_non_prod_account
  count    = length(local.digifact_non_prod_private_route_table_tags)

  resource_id = module.digifact_non_prod_vpc.private_route_table_ids[count.index]
  key         = "Name"
  value       = local.digifact_non_prod_private_route_table_tags[count.index]
}

################################################################################
# Private Route Table & IPv4 Routes
################################################################################

locals {
  private_route_table_ids = module.digifact_non_prod_vpc.private_route_table_ids
}

resource "aws_route" "digifact_non_prod_private_route_tables_route" {
  provider = aws.digifact_non_prod_account
  count    = length(local.private_route_table_ids)

  route_table_id         = local.private_route_table_ids[count.index]
  destination_cidr_block = "0.0.0.0/0"
  transit_gateway_id     = data.aws_ec2_transit_gateway.tgw_non_prod.id
}

################################################################################
# Database Route Table Tags
################################################################################

locals {
  digifact_non_prod_db_route_table_tags = [
    "acme-ldz-digifact-non-prod-db-route-table-01",
    "acme-ldz-digifact-non-prod-db-route-table-02"
  ]
}

resource "aws_ec2_tag" "digifact_non_prod_db_route_table_tags" {
  provider = aws.digifact_non_prod_account
  count    = length(local.digifact_non_prod_db_route_table_tags)

  resource_id = module.digifact_non_prod_vpc.database_route_table_ids[count.index]
  key         = "Name"
  value       = local.digifact_non_prod_db_route_table_tags[count.index]
}

################################################################################
# Database Route Table & IPv4 Routes
################################################################################

locals {
  db_route_table_ids = module.digifact_non_prod_vpc.database_route_table_ids
}

resource "aws_route" "digifact_non_prod_db_route_tables_route" {
  provider = aws.digifact_non_prod_account
  count    = length(local.db_route_table_ids)

  route_table_id         = local.db_route_table_ids[count.index]
  destination_cidr_block = "0.0.0.0/0"
  transit_gateway_id     = data.aws_ec2_transit_gateway.tgw_non_prod.id
}