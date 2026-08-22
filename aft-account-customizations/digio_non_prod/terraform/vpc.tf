################################################################################
# Virtual Private Cloud
################################################################################

locals {
  web_subnets = ["10.110.32.0/24", "10.110.33.0/24"]
  app_subnets = ["10.110.36.0/22", "10.110.40.0/22"]
  tgw_subnets = ["10.110.46.0/27", "10.110.46.32/27"]
}

locals {
  digio_non_prod_vpc_arguments = {
    name     = "acme-digio-non-prod-vpc"
    cidr     = "10.110.32.0/20"
    azs      = ["ap-southeast-1a", "ap-southeast-1b"]
    vpc_tags = {}

    create_igw = false

    private_subnets      = [local.web_subnets[0], local.web_subnets[1], local.app_subnets[0], local.app_subnets[1], local.tgw_subnets[0], local.tgw_subnets[1]]
    private_subnet_names = ["acme-digio-non-prod-web-subnet-01", "acme-digio-non-prod-web-subnet-02", "acme-digio-non-prod-app-subnet-01", "acme-digio-non-prod-app-subnet-02", "acme-digio-non-prod-tgw-subnet-01", "acme-digio-non-prod-tgw-subnet-02"]
    private_subnet_tags  = {}

    database_subnets                   = ["10.110.44.0/24", "10.110.45.0/24"]
    database_subnet_names              = ["acme-digio-non-prod-db-subnet-01", "acme-digio-non-prod-db-subnet-02"]
    database_subnet_tags               = {}
    create_database_subnet_route_table = true
  }
}

module "digio_non_prod_vpc" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-vpc?ref=main"

  providers = {
    aws = aws.digio_non_prod_account
  }

  name     = local.digio_non_prod_vpc_arguments.name
  cidr     = local.digio_non_prod_vpc_arguments.cidr
  azs      = local.digio_non_prod_vpc_arguments.azs
  vpc_tags = local.digio_non_prod_vpc_arguments.vpc_tags

  create_igw = local.digio_non_prod_vpc_arguments.create_igw

  private_subnets      = local.digio_non_prod_vpc_arguments.private_subnets
  private_subnet_names = local.digio_non_prod_vpc_arguments.private_subnet_names
  private_subnet_tags  = local.digio_non_prod_vpc_arguments.private_subnet_tags

  database_subnets                   = local.digio_non_prod_vpc_arguments.database_subnets
  database_subnet_names              = local.digio_non_prod_vpc_arguments.database_subnet_names
  database_subnet_tags               = local.digio_non_prod_vpc_arguments.database_subnet_tags
  create_database_subnet_route_table = local.digio_non_prod_vpc_arguments.create_database_subnet_route_table

  tags = var.defaults.tags
}