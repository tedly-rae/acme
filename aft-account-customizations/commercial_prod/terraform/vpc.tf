################################################################################
# Virtual Private Cloud
################################################################################

data "aws_caller_identity" "current" {
  provider = aws.current_account
}

locals {
  workload_name    = "commercial"
  workload_env     = "prod"
  prefix           = "${local.workload_name}-${local.workload_env}"
  account_id       = data.aws_caller_identity.current.account_id
  azs              = ["ap-southeast-1a", "ap-southeast-1b"]
  vpc_cidr         = "10.100.96.0/20"
  web_subnets      = ["10.100.96.0/24", "10.100.97.0/24"]
  app_subnets      = ["10.100.100.0/22", "10.100.104.0/22"]
  database_subnets = ["10.100.108.0/24", "10.100.109.0/24"]
  tgw_subnets      = ["10.100.110.0/27", "10.100.110.32/27"]
}

locals {
  vpc_arguments = {
    name                               = "acme-${local.prefix}-vpc"
    cidr                               = local.vpc_cidr
    azs                                = local.azs
    vpc_tags                           = {}
    private_subnet_tags                = {}
    database_subnet_tags               = {}
    create_igw                         = false
    create_database_subnet_route_table = true

    private_subnets = [
      local.web_subnets[0], local.web_subnets[1],
      local.app_subnets[0], local.app_subnets[1],
      local.tgw_subnets[0], local.tgw_subnets[1]
    ]
    private_subnet_names = [
      "acme-${local.prefix}-web-subnet-01", "acme-${local.prefix}-web-subnet-02",
      "acme-${local.prefix}-app-subnet-01", "acme-${local.prefix}-app-subnet-02",
      "acme-${local.prefix}-tgw-subnet-01", "acme-${local.prefix}-tgw-subnet-02"
    ]
    database_subnets      = local.database_subnets
    database_subnet_names = ["acme-${local.prefix}-db-subnet-01", "acme-${local.prefix}-db-subnet-02"]
  }
}

module "vpc" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-vpc?ref=main"
  providers = {
    aws = aws.current_account
  }

  name                               = local.vpc_arguments.name
  cidr                               = local.vpc_arguments.cidr
  azs                                = local.vpc_arguments.azs
  vpc_tags                           = local.vpc_arguments.vpc_tags
  create_igw                         = local.vpc_arguments.create_igw
  private_subnets                    = local.vpc_arguments.private_subnets
  private_subnet_names               = local.vpc_arguments.private_subnet_names
  private_subnet_tags                = local.vpc_arguments.private_subnet_tags
  database_subnets                   = local.vpc_arguments.database_subnets
  database_subnet_names              = local.vpc_arguments.database_subnet_names
  database_subnet_tags               = local.vpc_arguments.database_subnet_tags
  create_database_subnet_route_table = local.vpc_arguments.create_database_subnet_route_table
  tags                               = var.defaults.tags

  # enable_flow_log           = true
  # flow_log_destination_type = "s3"
  # flow_log_destination_arn  = "arn:aws:s3:::acme-digiretail-dev-s3-logs"
}
