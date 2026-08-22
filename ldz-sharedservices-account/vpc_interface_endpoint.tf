################################################################################
# VPC Interface Endpoint - AFT VPC
################################################################################

data "aws_security_group" "aft_endpoint_security_group" {
  filter {
    name   = "tag:Name"
    values = ["aft-endpoint-sg"]
  }
}

module "aft_secretsmanager_interface_endpoint" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-vpc/modules/vpc-endpoints?ref=main"

  vpc_id = data.aws_vpc.aft_management_vpc.id

  endpoints = {
    secretsmanager = {
      service             = "secretsmanager"
      private_dns_enabled = false
      security_group_ids  = [data.aws_security_group.aft_endpoint_security_group.id]
      subnet_ids          = data.aws_subnets.aft_private_subnets.ids
      tags                = { "Name" = "aft-secretsmanager-interface-endpoint" }
    },
  }

  tags = var.defaults.tags
}

module "aft_monitoring_interface_endpoint" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-vpc/modules/vpc-endpoints?ref=main"

  vpc_id = data.aws_vpc.aft_management_vpc.id

  endpoints = {
    monitoring = {
      service             = "monitoring"
      private_dns_enabled = false
      security_group_ids  = [data.aws_security_group.aft_endpoint_security_group.id]
      subnet_ids          = data.aws_subnets.aft_private_subnets.ids
      tags                = { "Name" = "aft-monitoring-interface-endpoint" }
    },
  }

  tags = var.defaults.tags
}

################################################################################
# VPC Interface Endpoint Tags - AFT VPC
################################################################################

locals {
  aft_api_ecr_interface_endpoint_tags = merge({ "Name" = "aft-api-ecr-interface-endpoint" }, var.defaults.tags)
  aft_dkr_ecr_interface_endpoint_tags = merge({ "Name" = "aft-dkr-ecr-interface-endpoint" }, var.defaults.tags)
  aft_sts_interface_endpoint_tags     = merge({ "Name" = "aft-sts-interface-endpoint" }, var.defaults.tags)
}

resource "aws_ec2_tag" "aft_api_ecr_interface_endpoint_tag" {
  for_each = local.aft_api_ecr_interface_endpoint_tags

  resource_id = data.aws_vpc_endpoint.endpoints["api_ecr"].id
  key         = each.key
  value       = each.value
}

resource "aws_ec2_tag" "aft_dkr_ecr_interface_endpoint_tag" {
  for_each = local.aft_dkr_ecr_interface_endpoint_tags

  resource_id = data.aws_vpc_endpoint.endpoints["dkr_ecr"].id
  key         = each.key
  value       = each.value
}

resource "aws_ec2_tag" "aft_sts_interface_endpoint_tag" {
  for_each = local.aft_sts_interface_endpoint_tags

  resource_id = data.aws_vpc_endpoint.endpoints["sts"].id
  key         = each.key
  value       = each.value
}
