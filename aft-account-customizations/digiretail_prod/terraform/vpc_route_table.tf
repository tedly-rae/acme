################################################################################
# Prod - Private Route Table Tags
################################################################################

locals {
  digiretail_prod_private_route_table_tags = [
    "acme-ldz-digiretail-prod-web-route-table-01",
    "acme-ldz-digiretail-prod-web-route-table-02",
    "acme-ldz-digiretail-prod-app-route-table-01",
    "acme-ldz-digiretail-prod-app-route-table-02",
    "acme-ldz-digiretail-prod-tgw-route-table-01",
    "acme-ldz-digiretail-prod-tgw-route-table-02"
  ]
}

resource "aws_ec2_tag" "digiretail_prod_private_route_table_tags" {
  provider = aws.digiretail_prod_account
  count    = length(local.digiretail_prod_private_route_table_tags)

  resource_id = module.digiretail_prod_vpc.private_route_table_ids[count.index]
  key         = "Name"
  value       = local.digiretail_prod_private_route_table_tags[count.index]
}

################################################################################
# Prod - Private Route Table & IPv4 Routes
################################################################################

locals {
  prod_private_route_table_ids = module.digiretail_prod_vpc.private_route_table_ids
}

resource "aws_route" "digiretail_prod_private_route_tables_route" {
  provider = aws.digiretail_prod_account
  count    = length(local.prod_private_route_table_ids)

  route_table_id         = local.prod_private_route_table_ids[count.index]
  destination_cidr_block = "0.0.0.0/0"
  transit_gateway_id     = data.aws_ec2_transit_gateway.tgw_prod.id
}

################################################################################
# Prod - Database Route Table Tags
################################################################################

locals {
  digiretail_prod_db_route_table_tags = [
    "acme-ldz-digiretail-prod-db-route-table-01",
    "acme-ldz-digiretail-prod-db-route-table-02"
  ]
}

resource "aws_ec2_tag" "digiretail_prod_db_route_table_tags" {
  provider = aws.digiretail_prod_account
  count    = length(local.digiretail_prod_db_route_table_tags)

  resource_id = module.digiretail_prod_vpc.database_route_table_ids[count.index]
  key         = "Name"
  value       = local.digiretail_prod_db_route_table_tags[count.index]
}

################################################################################
# Prod - Database Route Table & IPv4 Routes
################################################################################

locals {
  prod_db_route_table_ids = module.digiretail_prod_vpc.database_route_table_ids
}

resource "aws_route" "digiretail_prod_db_route_tables_route" {
  provider = aws.digiretail_prod_account
  count    = length(local.prod_db_route_table_ids)

  route_table_id         = local.prod_db_route_table_ids[count.index]
  destination_cidr_block = "0.0.0.0/0"
  transit_gateway_id     = data.aws_ec2_transit_gateway.tgw_prod.id
}

################################################################################
# DR - Private Route Table Tags
################################################################################

locals {
  digiretail_dr_private_route_table_tags = var.enable_dr ? [
    "acme-ldz-digiretail-dr-web-route-table-01",
    "acme-ldz-digiretail-dr-web-route-table-02",
    "acme-ldz-digiretail-dr-app-route-table-01",
    "acme-ldz-digiretail-dr-app-route-table-02",
    "acme-ldz-digiretail-dr-tgw-route-table-01",
    "acme-ldz-digiretail-dr-tgw-route-table-02"
  ] : []
}

resource "aws_ec2_tag" "digiretail_dr_private_route_table_tags" {
  provider = aws.digiretail_dr_account
  count    = var.enable_dr ? length(local.digiretail_dr_private_route_table_tags) : 0

  resource_id = module.digiretail_dr_vpc.private_route_table_ids[count.index]
  key         = "Name"
  value       = local.digiretail_dr_private_route_table_tags[count.index]
}

################################################################################
# DR - Private Route Table & IPv4 Routes
################################################################################

locals {
  dr_private_route_table_ids = var.enable_dr ? module.digiretail_dr_vpc[0].private_route_table_ids : []
}

resource "aws_route" "digiretail_dr_private_route_tables_route" {
  provider = aws.digiretail_dr_account
  count    = var.enable_dr ? length(local.dr_private_route_table_ids) : 0

  route_table_id         = local.dr_private_route_table_ids[count.index]
  destination_cidr_block = "0.0.0.0/0"
  transit_gateway_id     = data.aws_ec2_transit_gateway.tgw_dr.id
}

################################################################################
# DR - Database Route Table Tags
################################################################################

locals {
  digiretail_dr_db_route_table_tags = var.enable_dr ? [
    "acme-ldz-digiretail-dr-db-route-table-01",
    "acme-ldz-digiretail-dr-db-route-table-02"
  ] : []
}

resource "aws_ec2_tag" "digiretail_dr_db_route_table_tags" {
  provider = aws.digiretail_dr_account
  count    = var.enable_dr ? length(local.digiretail_dr_db_route_table_tags) : 0

  resource_id = module.digiretail_dr_vpc.database_route_table_ids[count.index]
  key         = "Name"
  value       = local.digiretail_dr_db_route_table_tags[count.index]
}

################################################################################
# DR - Database Route Table & IPv4 Routes
################################################################################

locals {
  dr_db_route_table_ids = var.enable_dr ? module.digiretail_dr_vpc[0].database_route_table_ids : []
}

resource "aws_route" "digiretail_dr_db_route_tables_route" {
  provider = aws.digiretail_dr_account
  count    = var.enable_dr ? length(local.dr_db_route_table_ids) : 0

  route_table_id         = local.dr_db_route_table_ids[count.index]
  destination_cidr_block = "0.0.0.0/0"
  transit_gateway_id     = data.aws_ec2_transit_gateway.tgw_dr.id
}