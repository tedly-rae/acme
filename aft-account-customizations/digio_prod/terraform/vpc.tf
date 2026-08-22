################################################################################
# Virtual Private Cloud - Prod
################################################################################

locals {
  prod_web_subnets = ["10.100.64.0/24", "10.100.65.0/24"]
  prod_app_subnets = ["10.100.68.0/22", "10.100.72.0/22"]
  prod_tgw_subnets = ["10.100.78.0/27", "10.100.78.32/27"]
}

locals {
  digio_prod_vpc_arguments = {
    name     = "acme-digio-prod-vpc"
    cidr     = "10.100.64.0/20"
    azs      = ["ap-southeast-1a", "ap-southeast-1b"]
    vpc_tags = {}

    create_igw = false

    private_subnets      = [local.prod_web_subnets[0], local.prod_web_subnets[1], local.prod_app_subnets[0], local.prod_app_subnets[1], local.prod_tgw_subnets[0], local.prod_tgw_subnets[1]]
    private_subnet_names = ["acme-digio-prod-web-subnet-01", "acme-digio-prod-web-subnet-02", "acme-digio-prod-app-subnet-01", "acme-digio-prod-app-subnet-02", "acme-digio-prod-tgw-subnet-01", "acme-digio-prod-tgw-subnet-02"]
    private_subnet_tags  = {}

    database_subnets                   = ["10.100.76.0/24", "10.100.77.0/24"]
    database_subnet_names              = ["acme-digio-prod-db-subnet-01", "acme-digio-prod-db-subnet-02"]
    database_subnet_tags               = {}
    create_database_subnet_route_table = true
  }
}

module "digio_prod_vpc" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-vpc?ref=main"

  providers = {
    aws = aws.digio_prod_account
  }

  name     = local.digio_prod_vpc_arguments.name
  cidr     = local.digio_prod_vpc_arguments.cidr
  azs      = local.digio_prod_vpc_arguments.azs
  vpc_tags = local.digio_prod_vpc_arguments.vpc_tags

  create_igw = local.digio_prod_vpc_arguments.create_igw

  private_subnets      = local.digio_prod_vpc_arguments.private_subnets
  private_subnet_names = local.digio_prod_vpc_arguments.private_subnet_names
  private_subnet_tags  = local.digio_prod_vpc_arguments.private_subnet_tags

  database_subnets                   = local.digio_prod_vpc_arguments.database_subnets
  database_subnet_names              = local.digio_prod_vpc_arguments.database_subnet_names
  database_subnet_tags               = local.digio_prod_vpc_arguments.database_subnet_tags
  create_database_subnet_route_table = local.digio_prod_vpc_arguments.create_database_subnet_route_table

  tags = var.defaults.tags
}

################################################################################
# Virtual Private Cloud - DR
################################################################################

locals {
  dr_web_subnets = ["10.100.80.0/24", "10.100.81.0/24"]
  dr_app_subnets = ["10.100.84.0/22", "10.100.88.0/22"]
  dr_tgw_subnets = ["10.100.94.0/27", "10.100.94.32/27"]
}

locals {
  digio_dr_vpc_arguments = {
    name     = "acme-digio-dr-vpc"
    cidr     = "10.100.80.0/20"
    azs      = ["ap-southeast-5a", "ap-southeast-5b"]
    vpc_tags = {}

    create_igw = false

    private_subnets      = [local.dr_web_subnets[0], local.dr_web_subnets[1], local.dr_app_subnets[0], local.dr_app_subnets[1], local.dr_tgw_subnets[0], local.dr_tgw_subnets[1]]
    private_subnet_names = ["acme-digio-dr-web-subnet-01", "acme-digio-dr-web-subnet-02", "acme-digio-dr-app-subnet-01", "acme-digio-dr-app-subnet-02", "acme-digio-dr-tgw-subnet-01", "acme-digio-dr-tgw-subnet-02"]
    private_subnet_tags  = {}

    database_subnets                   = ["10.100.92.0/24", "10.100.93.0/24"]
    database_subnet_names              = ["acme-digio-dr-db-subnet-01", "acme-digio-dr-db-subnet-02"]
    database_subnet_tags               = {}
    create_database_subnet_route_table = true
  }
}

module "digio_dr_vpc" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-vpc?ref=main"

  count = var.enable_dr ? 1 : 0

  providers = {
    aws = aws.digio_dr_account
  }

  name     = local.digio_dr_vpc_arguments.name
  cidr     = local.digio_dr_vpc_arguments.cidr
  azs      = local.digio_dr_vpc_arguments.azs
  vpc_tags = local.digio_dr_vpc_arguments.vpc_tags

  create_igw = local.digio_dr_vpc_arguments.create_igw

  private_subnets      = local.digio_dr_vpc_arguments.private_subnets
  private_subnet_names = local.digio_dr_vpc_arguments.private_subnet_names
  private_subnet_tags  = local.digio_dr_vpc_arguments.private_subnet_tags

  database_subnets                   = local.digio_dr_vpc_arguments.database_subnets
  database_subnet_names              = local.digio_dr_vpc_arguments.database_subnet_names
  database_subnet_tags               = local.digio_dr_vpc_arguments.database_subnet_tags
  create_database_subnet_route_table = local.digio_dr_vpc_arguments.create_database_subnet_route_table

  tags = var.dr_defaults.tags
}