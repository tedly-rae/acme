################################################################################
# Virtual Private Network
################################################################################

module "non_prod_vpn_gateway" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-vpn-gateway?ref=main"

  create_vpn_gateway_attachment     = true
  connect_to_transit_gateway        = true
  vpn_connection_static_routes_only = true

  vpc_id              = module.vpcs["acme-ldz-network-vpc-dmz-non-prod"].vpc_id
  transit_gateway_id  = module.tgws["acme-ldz-network-tgw-dmz-non-prod"].ec2_transit_gateway_id
  customer_gateway_id = module.vpcs["acme-ldz-network-vpc-dmz-non-prod"].cgw_ids[0]

  tags = var.defaults.tags
}

################################################################################
# Virtual Private Network - Connection & Transit Gateway Attachment Tags
################################################################################

resource "aws_ec2_tag" "dmz_vpn_connection_tags" {
  resource_id = module.non_prod_vpn_gateway.vpn_connection_id

  key   = "Name"
  value = "acme-ldz-network-vpn-connection-dmz"
}

resource "aws_ec2_tag" "dmz_vpn_tgw_attachment_tags" {
  depends_on  = [module.non_prod_vpn_gateway]
  resource_id = module.non_prod_vpn_gateway.vpn_connection_transit_gateway_attachment_id

  key   = "Name"
  value = "acme-ldz-network-vpn-dmz-tgw-attachment"
}