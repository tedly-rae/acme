################################################################################
# Virtual Private Cloud
################################################################################

locals {
  web_subnets = ["10.110.0.0/24", "10.110.1.0/24"]
  app_subnets = ["10.110.4.0/22", "10.110.8.0/22"]
  tgw_subnets = ["10.110.14.0/27", "10.110.14.32/27"]
}

locals {
  digifact_non_prod_vpc_arguments = {
    name     = "acme-digifact-non-prod-vpc"
    cidr     = "10.110.0.0/20"
    azs      = ["ap-southeast-1a", "ap-southeast-1b"]
    vpc_tags = {}

    create_igw = false

    private_subnets      = [local.web_subnets[0], local.web_subnets[1], local.app_subnets[0], local.app_subnets[1], local.tgw_subnets[0], local.tgw_subnets[1]]
    private_subnet_names = ["acme-digifact-non-prod-web-subnet-01", "acme-digifact-non-prod-web-subnet-02", "acme-digifact-non-prod-app-subnet-01", "acme-digifact-non-prod-app-subnet-02", "acme-digifact-non-prod-tgw-subnet-01", "acme-digifact-non-prod-tgw-subnet-02"]
    private_subnet_tags  = {}

    database_subnets                   = ["10.110.12.0/24", "10.110.13.0/24"]
    database_subnet_names              = ["acme-digifact-non-prod-db-subnet-01", "acme-digifact-non-prod-db-subnet-02"]
    database_subnet_tags               = {}
    create_database_subnet_route_table = true
  }
}

module "digifact_non_prod_vpc" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-vpc?ref=main"

  providers = {
    aws = aws.digifact_non_prod_account
  }

  name     = local.digifact_non_prod_vpc_arguments.name
  cidr     = local.digifact_non_prod_vpc_arguments.cidr
  azs      = local.digifact_non_prod_vpc_arguments.azs
  vpc_tags = local.digifact_non_prod_vpc_arguments.vpc_tags

  create_igw = local.digifact_non_prod_vpc_arguments.create_igw

  private_subnets      = local.digifact_non_prod_vpc_arguments.private_subnets
  private_subnet_names = local.digifact_non_prod_vpc_arguments.private_subnet_names
  private_subnet_tags  = local.digifact_non_prod_vpc_arguments.private_subnet_tags

  database_subnets                   = local.digifact_non_prod_vpc_arguments.database_subnets
  database_subnet_names              = local.digifact_non_prod_vpc_arguments.database_subnet_names
  database_subnet_tags               = local.digifact_non_prod_vpc_arguments.database_subnet_tags
  create_database_subnet_route_table = local.digifact_non_prod_vpc_arguments.create_database_subnet_route_table

  tags = var.defaults.tags
}