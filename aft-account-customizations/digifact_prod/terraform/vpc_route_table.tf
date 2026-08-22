################################################################################
# Prod - Private Route Table Tags
################################################################################

locals {
  digifact_prod_private_route_table_tags = [
    "acme-ldz-digifact-prod-web-route-table-01",
    "acme-ldz-digifact-prod-web-route-table-02",
    "acme-ldz-digifact-prod-app-route-table-01",
    "acme-ldz-digifact-prod-app-route-table-02",
    "acme-ldz-digifact-prod-tgw-route-table-01",
    "acme-ldz-digifact-prod-tgw-route-table-02"
  ]
}

resource "aws_ec2_tag" "digifact_prod_private_route_table_tags" {
  provider = aws.digifact_prod_account
  count    = length(local.digifact_prod_private_route_table_tags)

  resource_id = module.digifact_prod_vpc.private_route_table_ids[count.index]
  key         = "Name"
  value       = local.digifact_prod_private_route_table_tags[count.index]
}

################################################################################
# Prod - Private Route Table & IPv4 Routes
################################################################################

locals {
  prod_private_route_table_ids = module.digifact_prod_vpc.private_route_table_ids
}

resource "aws_route" "digifact_prod_private_route_tables_route" {
  provider = aws.digifact_prod_account
  count    = length(local.prod_private_route_table_ids)

  route_table_id         = local.prod_private_route_table_ids[count.index]
  destination_cidr_block = "0.0.0.0/0"
  transit_gateway_id     = data.aws_ec2_transit_gateway.tgw_prod.id
}

################################################################################
# Prod - Database Route Table Tags
################################################################################

locals {
  digifact_prod_db_route_table_tags = [
    "acme-ldz-digifact-prod-db-route-table-01",
    "acme-ldz-digifact-prod-db-route-table-02"
  ]
}

resource "aws_ec2_tag" "digifact_prod_db_route_table_tags" {
  provider = aws.digifact_prod_account
  count    = length(local.digifact_prod_db_route_table_tags)

  resource_id = module.digifact_prod_vpc.database_route_table_ids[count.index]
  key         = "Name"
  value       = local.digifact_prod_db_route_table_tags[count.index]
}

################################################################################
# Prod - Database Route Table & IPv4 Routes
################################################################################

locals {
  prod_db_route_table_ids = module.digifact_prod_vpc.database_route_table_ids
}

resource "aws_route" "digifact_prod_db_route_tables_route" {
  provider = aws.digifact_prod_account
  count    = length(local.prod_db_route_table_ids)

  route_table_id         = local.prod_db_route_table_ids[count.index]
  destination_cidr_block = "0.0.0.0/0"
  transit_gateway_id     = data.aws_ec2_transit_gateway.tgw_prod.id
}

################################################################################
# DR - Private Route Table Tags
################################################################################

locals {
  digifact_dr_private_route_table_tags = var.enable_dr ? [
    "acme-ldz-digifact-dr-web-route-table-01",
    "acme-ldz-digifact-dr-web-route-table-02",
    "acme-ldz-digifact-dr-app-route-table-01",
    "acme-ldz-digifact-dr-app-route-table-02",
    "acme-ldz-digifact-dr-tgw-route-table-01",
    "acme-ldz-digifact-dr-tgw-route-table-02"
  ] : []
}

resource "aws_ec2_tag" "digifact_dr_private_route_table_tags" {
  provider = aws.digifact_dr_account
  count    = var.enable_dr ? length(local.digifact_dr_private_route_table_tags) : 0

  resource_id = module.digifact_dr_vpc.private_route_table_ids[count.index]
  key         = "Name"
  value       = local.digifact_dr_private_route_table_tags[count.index]
}

################################################################################
# DR - Private Route Table & IPv4 Routes
################################################################################

locals {
  dr_private_route_table_ids = var.enable_dr ? module.digifact_dr_vpc[0].private_route_table_ids : []
}

resource "aws_route" "digifact_dr_private_route_tables_route" {
  provider = aws.digifact_dr_account
  count    = var.enable_dr ? length(local.dr_private_route_table_ids) : 0

  route_table_id         = local.dr_private_route_table_ids[count.index]
  destination_cidr_block = "0.0.0.0/0"
  transit_gateway_id     = data.aws_ec2_transit_gateway.tgw_dr.id
}

################################################################################
# DR - Database Route Table Tags
################################################################################

locals {
  digifact_dr_db_route_table_tags = var.enable_dr ? [
    "acme-ldz-digifact-dr-db-route-table-01",
    "acme-ldz-digifact-dr-db-route-table-02"
  ] : []
}

resource "aws_ec2_tag" "digifact_dr_db_route_table_tags" {
  provider = aws.digifact_dr_account
  count    = var.enable_dr ? length(local.digifact_dr_db_route_table_tags) : 0

  resource_id = module.digifact_dr_vpc.database_route_table_ids[count.index]
  key         = "Name"
  value       = local.digifact_dr_db_route_table_tags[count.index]
}

################################################################################
# DR - Database Route Table & IPv4 Routes
################################################################################

locals {
  dr_db_route_table_ids = var.enable_dr ? module.digifact_dr_vpc[0].database_route_table_ids : []
}

resource "aws_route" "digifact_dr_db_route_tables_route" {
  provider = aws.digifact_dr_account
  count    = var.enable_dr ? length(local.dr_db_route_table_ids) : 0

  route_table_id         = local.dr_db_route_table_ids[count.index]
  destination_cidr_block = "0.0.0.0/0"
  transit_gateway_id     = data.aws_ec2_transit_gateway.tgw_dr.id
}