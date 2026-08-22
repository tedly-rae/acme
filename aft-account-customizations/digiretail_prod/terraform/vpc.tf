################################################################################
# Virtual Private Cloud - Prod
################################################################################

locals {
  prod_web_subnets = ["10.100.32.0/24", "10.100.33.0/24"]
  prod_app_subnets = ["10.100.36.0/22", "10.100.40.0/22"]
  prod_tgw_subnets = ["10.100.46.0/27", "10.100.46.32/27"]
}

locals {
  digiretail_prod_vpc_arguments = {
    name     = "acme-digiretail-prod-vpc"
    cidr     = "10.100.32.0/20"
    azs      = ["ap-southeast-1a", "ap-southeast-1b"]
    vpc_tags = {}

    create_igw = false

    private_subnets      = [local.prod_web_subnets[0], local.prod_web_subnets[1], local.prod_app_subnets[0], local.prod_app_subnets[1], local.prod_tgw_subnets[0], local.prod_tgw_subnets[1]]
    private_subnet_names = ["acme-digiretail-prod-web-subnet-01", "acme-digiretail-prod-web-subnet-02", "acme-digiretail-prod-app-subnet-01", "acme-digiretail-prod-app-subnet-02", "acme-digiretail-prod-tgw-subnet-01", "acme-digiretail-prod-tgw-subnet-02"]
    private_subnet_tags  = {}

    database_subnets                   = ["10.100.44.0/24", "10.100.45.0/24"]
    database_subnet_names              = ["acme-digiretail-prod-db-subnet-01", "acme-digiretail-prod-db-subnet-02"]
    database_subnet_tags               = {}
    create_database_subnet_route_table = true
  }
}

module "digiretail_prod_vpc" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-vpc?ref=main"

  providers = {
    aws = aws.digiretail_prod_account
  }

  name     = local.digiretail_prod_vpc_arguments.name
  cidr     = local.digiretail_prod_vpc_arguments.cidr
  azs      = local.digiretail_prod_vpc_arguments.azs
  vpc_tags = local.digiretail_prod_vpc_arguments.vpc_tags

  create_igw = local.digiretail_prod_vpc_arguments.create_igw

  private_subnets      = local.digiretail_prod_vpc_arguments.private_subnets
  private_subnet_names = local.digiretail_prod_vpc_arguments.private_subnet_names
  private_subnet_tags  = local.digiretail_prod_vpc_arguments.private_subnet_tags

  database_subnets                   = local.digiretail_prod_vpc_arguments.database_subnets
  database_subnet_names              = local.digiretail_prod_vpc_arguments.database_subnet_names
  database_subnet_tags               = local.digiretail_prod_vpc_arguments.database_subnet_tags
  create_database_subnet_route_table = local.digiretail_prod_vpc_arguments.create_database_subnet_route_table

  tags = var.defaults.tags
}

################################################################################
# Virtual Private Cloud - DR
################################################################################

locals {
  dr_web_subnets = ["10.100.48.0/24", "10.100.49.0/24"]
  dr_app_subnets = ["10.100.52.0/22", "10.100.56.0/22"]
  dr_tgw_subnets = ["10.100.62.0/27", "10.100.62.32/27"]
}

locals {
  digiretail_dr_vpc_arguments = {
    name     = "acme-digiretail-dr-vpc"
    cidr     = "10.100.48.0/20"
    azs      = ["ap-southeast-5a", "ap-southeast-5b"]
    vpc_tags = {}

    create_igw = false

    private_subnets      = [local.dr_web_subnets[0], local.dr_web_subnets[1], local.dr_app_subnets[0], local.dr_app_subnets[1], local.dr_tgw_subnets[0], local.dr_tgw_subnets[1]]
    private_subnet_names = ["acme-digiretail-dr-web-subnet-01", "acme-digiretail-dr-web-subnet-02", "acme-digiretail-dr-app-subnet-01", "acme-digiretail-dr-app-subnet-02", "acme-digiretail-dr-tgw-subnet-01", "acme-digiretail-dr-tgw-subnet-02"]
    private_subnet_tags  = {}

    database_subnets                   = ["10.100.60.0/24", "10.100.61.0/24"]
    database_subnet_names              = ["acme-digiretail-dr-db-subnet-01", "acme-digiretail-dr-db-subnet-02"]
    database_subnet_tags               = {}
    create_database_subnet_route_table = true
  }
}

module "digiretail_dr_vpc" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-vpc?ref=main"

  count = var.enable_dr ? 1 : 0

  providers = {
    aws = aws.digiretail_dr_account
  }

  name     = local.digiretail_dr_vpc_arguments.name
  cidr     = local.digiretail_dr_vpc_arguments.cidr
  azs      = local.digiretail_dr_vpc_arguments.azs
  vpc_tags = local.digiretail_dr_vpc_arguments.vpc_tags

  create_igw = local.digiretail_dr_vpc_arguments.create_igw

  private_subnets      = local.digiretail_dr_vpc_arguments.private_subnets
  private_subnet_names = local.digiretail_dr_vpc_arguments.private_subnet_names
  private_subnet_tags  = local.digiretail_dr_vpc_arguments.private_subnet_tags

  database_subnets                   = local.digiretail_dr_vpc_arguments.database_subnets
  database_subnet_names              = local.digiretail_dr_vpc_arguments.database_subnet_names
  database_subnet_tags               = local.digiretail_dr_vpc_arguments.database_subnet_tags
  create_database_subnet_route_table = local.digiretail_dr_vpc_arguments.create_database_subnet_route_table

  tags = var.dr_defaults.tags
}