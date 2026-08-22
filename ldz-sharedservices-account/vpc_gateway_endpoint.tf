locals {
  service_type                           = "Gateway"
  s3_gateway_endpoint_service_name       = "s3"
  dynamodb_gateway_endpoint_service_name = "dynamodb"
}

################################################################################
# VPC Endpoint Policy - Monitoring Prod VPC
################################################################################

# data "aws_iam_policy_document" "monitoring_prod_vpc_endpoint_policy" {
#   statement {
#     effect    = "Allow"
#     actions   = ["*"]
#     resources = ["*"]

#     principals {
#       type        = "*"
#       identifiers = ["*"]
#     }
#   }
# }

################################################################################
# VPC Gateway Endpoint - Monitoring Prod VPC
################################################################################

# locals {
#   monitoring_prod_route_table_ids = flatten([module.vpcs["acme-ldz-sharedsvc-vpc-monitoring-prod"].private_route_table_ids])
#   monitoring_prod_policy          = data.aws_iam_policy_document.monitoring_prod_vpc_endpoint_policy.json

#   monitoring_prod_s3_gateway_endpoint_tags = {
#     "Name" = "acme-ldz-sharedsvc-vpc-monitoring-prod-s3-gateway-endpoint"
#   }

#   monitoring_prod_dynamodb_gateway_endpoint_tags = {
#     "Name" = "acme-ldz-sharedsvc-vpc-monitoring-prod-dynamodb-gateway-endpoint"
#   }
# }

# module "monitoring_prod_vpc_endpoint" {
#   source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-vpc/modules/vpc-endpoints?ref=main"

#   vpc_id = module.vpcs["acme-ldz-sharedsvc-vpc-monitoring-prod"].vpc_id

#   endpoints = {
#     s3_gateway_endpoint = {
#       service         = local.s3_gateway_endpoint_service_name
#       service_type    = local.service_type
#       route_table_ids = local.monitoring_prod_route_table_ids
#       policy          = local.monitoring_prod_policy
#       tags            = local.monitoring_prod_s3_gateway_endpoint_tags
#     },
#     dynamodb_gateway_endpoint = {
#       service         = local.dynamodb_gateway_endpoint_service_name
#       service_type    = local.service_type
#       route_table_ids = local.monitoring_prod_route_table_ids
#       policy          = local.monitoring_prod_policy
#       tags            = local.monitoring_prod_dynamodb_gateway_endpoint_tags
#     },
#   }

#   tags = var.defaults.tags
# }

################################################################################
# VPC Endpoint Policy - Monitoring Non-Prod VPC
################################################################################

data "aws_iam_policy_document" "monitoring_non_prod_vpc_endpoint_policy" {
  statement {
    effect    = "Allow"
    actions   = ["*"]
    resources = ["*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }
  }
}

################################################################################
# VPC Gateway Endpoint - Monitoring Non-Prod VPC
################################################################################

locals {
  monitoring_non_prod_route_table_ids = flatten([module.vpcs["acme-ldz-sharedsvc-vpc-monitoring-non-prod"].private_route_table_ids])
  monitoring_non_prod_policy          = data.aws_iam_policy_document.monitoring_non_prod_vpc_endpoint_policy.json

  monitoring_non_prod_s3_gateway_endpoint_tags = {
    "Name" = "acme-ldz-sharedsvc-vpc-monitoring-non-prod-s3-gateway-endpoint"
  }

  monitoring_non_prod_dynamodb_gateway_endpoint_tags = {
    "Name" = "acme-ldz-sharedsvc-vpc-monitoring-non-prod-dynamodb-gateway-endpoint"
  }
}

module "monitoring_non_prod_vpc_endpoint" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-vpc/modules/vpc-endpoints?ref=main"

  vpc_id = module.vpcs["acme-ldz-sharedsvc-vpc-monitoring-non-prod"].vpc_id

  endpoints = {
    s3_gateway_endpoint = {
      service         = local.s3_gateway_endpoint_service_name
      service_type    = local.service_type
      route_table_ids = local.monitoring_non_prod_route_table_ids
      policy          = local.monitoring_non_prod_policy
      tags            = local.monitoring_non_prod_s3_gateway_endpoint_tags
    },
    dynamodb_gateway_endpoint = {
      service         = local.dynamodb_gateway_endpoint_service_name
      service_type    = local.service_type
      route_table_ids = local.monitoring_non_prod_route_table_ids
      policy          = local.monitoring_non_prod_policy
      tags            = local.monitoring_non_prod_dynamodb_gateway_endpoint_tags
    },
  }

  tags = var.defaults.tags
}

################################################################################
# VPC Gateway Endpoint Tags - AFT VPC
################################################################################

locals {
  aft_s3_gateway_endpoint_tags       = merge({ "Name" = "aft-s3-gateway-endpoint" }, var.defaults.tags)
  aft_dynamodb_gateway_endpoint_tags = merge({ "Name" = "aft-dynamodb-gateway-endpoint" }, var.defaults.tags)
}

resource "aws_ec2_tag" "aft_s3_gateway_endpoint_tag" {
  for_each = local.aft_s3_gateway_endpoint_tags

  resource_id = data.aws_vpc_endpoint.endpoints["s3"].id
  key         = each.key
  value       = each.value
}

resource "aws_ec2_tag" "aft_dynamodb_gateway_endpoint_tag" {
  for_each = local.aft_dynamodb_gateway_endpoint_tags

  resource_id = data.aws_vpc_endpoint.endpoints["dynamodb"].id
  key         = each.key
  value       = each.value
}