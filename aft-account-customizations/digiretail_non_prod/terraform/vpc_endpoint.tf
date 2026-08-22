################################################################################
# VPC Endpoint Policy
################################################################################

data "aws_iam_policy_document" "digiretail_non_prod_vpc_endpoint_policy" {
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
# VPC Endpoint
################################################################################

locals {
  service_type    = "Gateway"
  route_table_ids = flatten([module.digiretail_non_prod_vpc.private_route_table_ids, module.digiretail_non_prod_vpc.database_route_table_ids])
  policy          = data.aws_iam_policy_document.digiretail_non_prod_vpc_endpoint_policy.json

  s3_gateway_endpoint_service_name = "s3"
  s3_gateway_endpoint_tags = {
    "Name" = "acme-digiretail-non-prod-s3-gateway-endpoint"
  }

  dynamodb_gateway_endpoint_service_name = "dynamodb"
  dynamodb_gateway_endpoint_tags = {
    "Name" = "acme-digiretail-non-prod-dynamodb-gateway-endpoint"
  }
}

module "digiretail_non_prod_vpc_endpoint" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-vpc/modules/vpc-endpoints?ref=main"

  providers = {
    aws = aws.digiretail_non_prod_account
  }

  vpc_id = module.digiretail_non_prod_vpc.vpc_id

  endpoints = {
    s3_gateway_endpoint = {
      service         = local.s3_gateway_endpoint_service_name
      service_type    = local.service_type
      route_table_ids = local.route_table_ids
      policy          = local.policy
      tags            = local.s3_gateway_endpoint_tags
    },
    dynamodb_gateway_endpoint = {
      service         = local.dynamodb_gateway_endpoint_service_name
      service_type    = local.service_type
      route_table_ids = local.route_table_ids
      policy          = local.policy
      tags            = local.dynamodb_gateway_endpoint_tags
    },
  }

  tags = var.defaults.tags
}