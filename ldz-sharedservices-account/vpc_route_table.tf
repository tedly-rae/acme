################################################################################
# AFT VPC - Route Table & IPv4 Routes
################################################################################

resource "aws_route" "aft_private_route_tables_route" {
  count                  = length(data.aws_route_tables.aft_private_route_tables.ids)
  route_table_id         = tolist(data.aws_route_tables.aft_private_route_tables.ids)[count.index]
  destination_cidr_block = "0.0.0.0/0"
  transit_gateway_id     = data.aws_ec2_transit_gateway.tgw.id
}

resource "aws_route" "aft_public_route_table_route" {
  count                  = length(data.aws_route_tables.aft_public_route_table.ids)
  route_table_id         = tolist(data.aws_route_tables.aft_public_route_table.ids)[count.index]
  destination_cidr_block = "0.0.0.0/0"
  transit_gateway_id     = data.aws_ec2_transit_gateway.tgw.id
}

################################################################################
# Monitoring Prod VPC - Private Route Table Tags
################################################################################

# locals {
#   monitoring_prod_private_route_table_tags = [
#     "acme-ldz-sharedsvc-private-route-table-monitoring-prod-01",
#     "acme-ldz-sharedsvc-private-route-table-monitoring-prod-02"
#   ]
# }

# resource "aws_ec2_tag" "monitoring_prod_private_route_table_tags" {
#   count = length(local.monitoring_prod_private_route_table_tags)

#   resource_id = module.vpcs["acme-ldz-sharedsvc-vpc-monitoring-prod"].private_route_table_ids[count.index]
#   key         = "Name"
#   value       = local.monitoring_prod_private_route_table_tags[count.index]
# }

################################################################################
# Monitoring Prod VPC - Route Table & IPv4 Routes
################################################################################

# resource "aws_route" "monitoring_prod_private_route_tables_route" {
#   count                  = length(module.vpcs["acme-ldz-sharedsvc-vpc-monitoring-prod"].private_route_table_ids)
#   route_table_id         = tolist(module.vpcs["acme-ldz-sharedsvc-vpc-monitoring-prod"].private_route_table_ids)[count.index]
#   destination_cidr_block = "0.0.0.0/0"
#   transit_gateway_id     = data.aws_ec2_transit_gateway.tgw.id
# }

################################################################################
# Monitoring Non-Prod VPC - Private Route Table Tags
################################################################################

locals {
  monitoring_non_prod_private_route_table_tags = [
    "acme-ldz-sharedsvc-private-route-table-monitoring-non-prod-01",
    "acme-ldz-sharedsvc-private-route-table-monitoring-non-prod-02"
  ]
}

resource "aws_ec2_tag" "monitoring_non_prod_private_route_table_tags" {
  count = length(local.monitoring_non_prod_private_route_table_tags)

  resource_id = module.vpcs["acme-ldz-sharedsvc-vpc-monitoring-non-prod"].private_route_table_ids[count.index]
  key         = "Name"
  value       = local.monitoring_non_prod_private_route_table_tags[count.index]
}

################################################################################
# Monitoring Non-Prod VPC - Route Table & IPv4 Routes
################################################################################

resource "aws_route" "monitoring_non_prod_private_route_tables_route" {
  count                  = length(module.vpcs["acme-ldz-sharedsvc-vpc-monitoring-non-prod"].private_route_table_ids)
  route_table_id         = tolist(module.vpcs["acme-ldz-sharedsvc-vpc-monitoring-non-prod"].private_route_table_ids)[count.index]
  destination_cidr_block = "0.0.0.0/0"
  transit_gateway_id     = data.aws_ec2_transit_gateway.tgw.id
}