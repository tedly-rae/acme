################################################################################
# Virtual Private Cloud - Prod
################################################################################

locals {
  prod_web_subnets = ["10.100.0.0/24", "10.100.1.0/24"]
  prod_app_subnets = ["10.100.4.0/22", "10.100.8.0/22"]
  prod_tgw_subnets = ["10.100.14.0/27", "10.100.14.32/27"]
}

locals {
  digifact_prod_vpc_arguments = {
    name     = "acme-digifact-prod-vpc"
    cidr     = "10.100.0.0/20"
    azs      = ["ap-southeast-1a", "ap-southeast-1b"]
    vpc_tags = {}

    create_igw = false

    private_subnets      = [local.prod_web_subnets[0], local.prod_web_subnets[1], local.prod_app_subnets[0], local.prod_app_subnets[1], local.prod_tgw_subnets[0], local.prod_tgw_subnets[1]]
    private_subnet_names = ["acme-digifact-prod-web-subnet-01", "acme-digifact-prod-web-subnet-02", "acme-digifact-prod-app-subnet-01", "acme-digifact-prod-app-subnet-02", "acme-digifact-prod-tgw-subnet-01", "acme-digifact-prod-tgw-subnet-02"]
    private_subnet_tags  = {}

    database_subnets                   = ["10.100.12.0/24", "10.100.13.0/24"]
    database_subnet_names              = ["acme-digifact-prod-db-subnet-01", "acme-digifact-prod-db-subnet-02"]
    database_subnet_tags               = {}
    create_database_subnet_route_table = true
  }
}

module "digifact_prod_vpc" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-vpc?ref=main"

  providers = {
    aws = aws.digifact_prod_account
  }

  name     = local.digifact_prod_vpc_arguments.name
  cidr     = local.digifact_prod_vpc_arguments.cidr
  azs      = local.digifact_prod_vpc_arguments.azs
  vpc_tags = local.digifact_prod_vpc_arguments.vpc_tags

  create_igw = local.digifact_prod_vpc_arguments.create_igw

  private_subnets      = local.digifact_prod_vpc_arguments.private_subnets
  private_subnet_names = local.digifact_prod_vpc_arguments.private_subnet_names
  private_subnet_tags  = local.digifact_prod_vpc_arguments.private_subnet_tags

  database_subnets                   = local.digifact_prod_vpc_arguments.database_subnets
  database_subnet_names              = local.digifact_prod_vpc_arguments.database_subnet_names
  database_subnet_tags               = local.digifact_prod_vpc_arguments.database_subnet_tags
  create_database_subnet_route_table = local.digifact_prod_vpc_arguments.create_database_subnet_route_table

  tags = var.defaults.tags
}

################################################################################
# Virtual Private Cloud - DR
################################################################################

locals {
  dr_web_subnets = ["10.100.16.0/24", "10.100.17.0/24"]
  dr_app_subnets = ["10.100.20.0/22", "10.100.24.0/22"]
  dr_tgw_subnets = ["10.100.30.0/27", "10.100.30.32/27"]
}

locals {
  digifact_dr_vpc_arguments = {
    name     = "acme-digifact-dr-vpc"
    cidr     = "10.100.16.0/20"
    azs      = ["ap-southeast-5a", "ap-southeast-5b"]
    vpc_tags = {}

    create_igw = false

    private_subnets      = [local.dr_web_subnets[0], local.dr_web_subnets[1], local.dr_app_subnets[0], local.dr_app_subnets[1], local.dr_tgw_subnets[0], local.dr_tgw_subnets[1]]
    private_subnet_names = ["acme-digifact-dr-web-subnet-01", "acme-digifact-dr-web-subnet-02", "acme-digifact-dr-app-subnet-01", "acme-digifact-dr-app-subnet-02", "acme-digifact-dr-tgw-subnet-01", "acme-digifact-dr-tgw-subnet-02"]
    private_subnet_tags  = {}

    database_subnets                   = ["10.100.28.0/24", "10.100.29.0/24"]
    database_subnet_names              = ["acme-digifact-dr-db-subnet-01", "acme-digifact-dr-db-subnet-02"]
    database_subnet_tags               = {}
    create_database_subnet_route_table = true
  }
}

module "digifact_dr_vpc" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-vpc?ref=main"

  count = var.enable_dr ? 1 : 0

  providers = {
    aws = aws.digifact_dr_account
  }

  name     = local.digifact_dr_vpc_arguments.name
  cidr     = local.digifact_dr_vpc_arguments.cidr
  azs      = local.digifact_dr_vpc_arguments.azs
  vpc_tags = local.digifact_dr_vpc_arguments.vpc_tags

  create_igw = local.digifact_dr_vpc_arguments.create_igw

  private_subnets      = local.digifact_dr_vpc_arguments.private_subnets
  private_subnet_names = local.digifact_dr_vpc_arguments.private_subnet_names
  private_subnet_tags  = local.digifact_dr_vpc_arguments.private_subnet_tags

  database_subnets                   = local.digifact_dr_vpc_arguments.database_subnets
  database_subnet_names              = local.digifact_dr_vpc_arguments.database_subnet_names
  database_subnet_tags               = local.digifact_dr_vpc_arguments.database_subnet_tags
  create_database_subnet_route_table = local.digifact_dr_vpc_arguments.create_database_subnet_route_table

  tags = var.dr_defaults.tags
}