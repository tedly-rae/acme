################################################################################
# DMZ VPC - Private Route Table Tags
################################################################################

locals {
  dmz_private_route_table_tags = [
    "acme-ldz-network-private-route-table-dmz-01",
    "acme-ldz-network-private-route-table-dmz-02"
  ]
}

resource "aws_ec2_tag" "dmz_private_route_table_tags" {
  count = length(local.dmz_private_route_table_tags)

  resource_id = module.vpcs["acme-ldz-network-vpc-dmz-non-prod"].private_route_table_ids[count.index]
  key         = "Name"
  value       = local.dmz_private_route_table_tags[count.index]
}

################################################################################
# DMZ VPC - Route Table & IPv4 Routes
################################################################################

locals {
  dmz_routes = [
    "10.120.0.0/14",
    "10.100.0.0/14",
    "10.110.0.0/14"
  ]
}

resource "aws_route" "dmz_public_route_table_routes" {
  for_each = toset(local.dmz_routes)

  destination_cidr_block = each.value
  route_table_id         = module.vpcs["acme-ldz-network-vpc-dmz-non-prod"].public_route_table_ids[0]
  transit_gateway_id     = module.tgws["acme-ldz-network-tgw-dmz-non-prod"].ec2_transit_gateway_id
}

resource "aws_route" "dmz_private_route_table_01_routes" {
  for_each = toset(local.dmz_routes)

  destination_cidr_block = each.value
  route_table_id         = module.vpcs["acme-ldz-network-vpc-dmz-non-prod"].private_route_table_ids[0]
  transit_gateway_id     = module.tgws["acme-ldz-network-tgw-dmz-non-prod"].ec2_transit_gateway_id
}

resource "aws_route" "dmz_private_route_table_02_routes" {
  for_each = toset(local.dmz_routes)

  destination_cidr_block = each.value
  route_table_id         = module.vpcs["acme-ldz-network-vpc-dmz-non-prod"].private_route_table_ids[1]
  transit_gateway_id     = module.tgws["acme-ldz-network-tgw-dmz-non-prod"].ec2_transit_gateway_id
}

################################################################################
# Inspection VPC - Private Route Table Tags
################################################################################

locals {
  inspection_private_route_table_tags = [
    "acme-ldz-network-firewall-route-table-inspection-01",
    "acme-ldz-network-firewall-route-table-inspection-02",
    "acme-ldz-network-tgw-route-table-inspection-01",
    "acme-ldz-network-tgw-route-table-inspection-02"
  ]
}

resource "aws_ec2_tag" "inspection_private_route_table_tags" {
  count = length(local.inspection_private_route_table_tags)

  resource_id = module.vpcs["acme-ldz-network-vpc-inspection"].private_route_table_ids[count.index]
  key         = "Name"
  value       = local.inspection_private_route_table_tags[count.index]
}

################################################################################
# Inspection VPC - Route Table & IPv4 Routes
################################################################################

resource "aws_route" "inspection_network_firewall_route_table_01_route" {
  destination_cidr_block = "0.0.0.0/0"
  route_table_id         = module.vpcs["acme-ldz-network-vpc-inspection"].private_route_table_ids[0]
  transit_gateway_id     = module.tgws["acme-ldz-network-tgw-dmz-non-prod"].ec2_transit_gateway_id
}

resource "aws_route" "inspection_network_firewall_route_table_02_route" {
  destination_cidr_block = "0.0.0.0/0"
  route_table_id         = module.vpcs["acme-ldz-network-vpc-inspection"].private_route_table_ids[1]
  transit_gateway_id     = module.tgws["acme-ldz-network-tgw-dmz-non-prod"].ec2_transit_gateway_id
}

resource "aws_route" "inspection_transit_gateway_route_table_01_route" {
  destination_cidr_block = "0.0.0.0/0"
  route_table_id         = module.vpcs["acme-ldz-network-vpc-inspection"].private_route_table_ids[2]
  vpc_endpoint_id        = local.nfw_endpoints["ap-southeast-1a"]
}

resource "aws_route" "inspection_transit_gateway_route_table_02_route" {
  destination_cidr_block = "0.0.0.0/0"
  route_table_id         = module.vpcs["acme-ldz-network-vpc-inspection"].private_route_table_ids[3]
  vpc_endpoint_id        = local.nfw_endpoints["ap-southeast-1b"]
}