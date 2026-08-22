locals {
  service_type                           = "Gateway"
  s3_gateway_endpoint_service_name       = "s3"
  dynamodb_gateway_endpoint_service_name = "dynamodb"
}

################################################################################
# VPC Endpoint Policy - Prod
################################################################################

data "aws_iam_policy_document" "digio_prod_vpc_endpoint_policy" {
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
# VPC Gateway Endpoint - Prod
################################################################################

locals {
  prod_route_table_ids = flatten([module.digio_prod_vpc.private_route_table_ids, module.digio_prod_vpc.database_route_table_ids])
  prod_policy          = data.aws_iam_policy_document.digio_prod_vpc_endpoint_policy.json

  prod_s3_gateway_endpoint_tags = {
    "Name" = "acme-digio-prod-s3-gateway-endpoint"
  }

  prod_dynamodb_gateway_endpoint_tags = {
    "Name" = "acme-digio-prod-dynamodb-gateway-endpoint"
  }
}

module "digio_prod_vpc_endpoint" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-vpc/modules/vpc-endpoints?ref=main"

  providers = {
    aws = aws.digio_prod_account
  }

  vpc_id = module.digio_prod_vpc.vpc_id

  endpoints = {
    s3_gateway_endpoint = {
      service         = local.s3_gateway_endpoint_service_name
      service_type    = local.service_type
      route_table_ids = local.prod_route_table_ids
      policy          = local.prod_policy
      tags            = local.prod_s3_gateway_endpoint_tags
    },
    dynamodb_gateway_endpoint = {
      service         = local.dynamodb_gateway_endpoint_service_name
      service_type    = local.service_type
      route_table_ids = local.prod_route_table_ids
      policy          = local.prod_policy
      tags            = local.prod_dynamodb_gateway_endpoint_tags
    },
  }

  tags = var.defaults.tags
}

################################################################################
# VPC Endpoint Policy - DR
################################################################################

data "aws_iam_policy_document" "digio_dr_vpc_endpoint_policy" {
  count = var.enable_dr ? 1 : 0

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
# VPC Gateway Endpoint - DR
################################################################################

locals {
  dr_route_table_ids = var.enable_dr ? flatten([
    module.digio_dr_vpc[0].private_route_table_ids,
    module.digio_dr_vpc[0].database_route_table_ids
  ]) : []

  dr_policy = var.enable_dr ? data.aws_iam_policy_document.digio_dr_vpc_endpoint_policy[0].json : null

  dr_s3_gateway_endpoint_tags = {
    "Name" = "acme-digio-dr-s3-gateway-endpoint"
  }

  dr_dynamodb_gateway_endpoint_tags = {
    "Name" = "acme-digio-dr-dynamodb-gateway-endpoint"
  }
}

module "digio_dr_vpc_endpoint" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-vpc/modules/vpc-endpoints?ref=main"

  count = var.enable_dr ? 1 : 0

  providers = {
    aws = aws.digio_dr_account
  }

  vpc_id = module.digio_dr_vpc[0].vpc_id

  endpoints = {
    s3_gateway_endpoint = {
      service         = local.s3_gateway_endpoint_service_name
      service_type    = local.service_type
      route_table_ids = local.dr_route_table_ids
      policy          = local.dr_policy
      tags            = local.dr_s3_gateway_endpoint_tags
    },
    dynamodb_gateway_endpoint = {
      service         = local.dynamodb_gateway_endpoint_service_name
      service_type    = local.service_type
      route_table_ids = local.dr_route_table_ids
      policy          = local.dr_policy
      tags            = local.dr_dynamodb_gateway_endpoint_tags
    },
  }

  tags = var.dr_defaults.tags
}