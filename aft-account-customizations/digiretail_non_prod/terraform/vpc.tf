################################################################################
# Virtual Private Cloud
################################################################################

locals {
  web_subnets = ["10.110.16.0/24", "10.110.17.0/24"]
  app_subnets = ["10.110.20.0/22", "10.110.24.0/22"]
  tgw_subnets = ["10.110.30.0/27", "10.110.30.32/27"]
}

locals {
  digiretail_non_prod_vpc_arguments = {
    name     = "acme-digiretail-non-prod-vpc"
    cidr     = "10.110.16.0/20"
    azs      = ["ap-southeast-1a", "ap-southeast-1b"]
    vpc_tags = {}

    create_igw = false

    private_subnets      = [local.web_subnets[0], local.web_subnets[1], local.app_subnets[0], local.app_subnets[1], local.tgw_subnets[0], local.tgw_subnets[1]]
    private_subnet_names = ["acme-digiretail-non-prod-web-subnet-01", "acme-digiretail-non-prod-web-subnet-02", "acme-digiretail-non-prod-app-subnet-01", "acme-digiretail-non-prod-app-subnet-02", "acme-digiretail-non-prod-tgw-subnet-01", "acme-digiretail-non-prod-tgw-subnet-02"]
    private_subnet_tags  = {}

    database_subnets                   = ["10.110.28.0/24", "10.110.29.0/24"]
    database_subnet_names              = ["acme-digiretail-non-prod-db-subnet-01", "acme-digiretail-non-prod-db-subnet-02"]
    database_subnet_tags               = {}
    create_database_subnet_route_table = true
  }
}

module "digiretail_non_prod_vpc" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-vpc?ref=main"

  providers = {
    aws = aws.digiretail_non_prod_account
  }

  name     = local.digiretail_non_prod_vpc_arguments.name
  cidr     = local.digiretail_non_prod_vpc_arguments.cidr
  azs      = local.digiretail_non_prod_vpc_arguments.azs
  vpc_tags = local.digiretail_non_prod_vpc_arguments.vpc_tags

  create_igw = local.digiretail_non_prod_vpc_arguments.create_igw

  enable_flow_log           = true
  flow_log_destination_type = "s3"
  flow_log_destination_arn  = "arn:aws:s3:::acme-digiretail-dev-s3-logs"

  private_subnets      = local.digiretail_non_prod_vpc_arguments.private_subnets
  private_subnet_names = local.digiretail_non_prod_vpc_arguments.private_subnet_names
  private_subnet_tags  = local.digiretail_non_prod_vpc_arguments.private_subnet_tags

  database_subnets                   = local.digiretail_non_prod_vpc_arguments.database_subnets
  database_subnet_names              = local.digiretail_non_prod_vpc_arguments.database_subnet_names
  database_subnet_tags               = local.digiretail_non_prod_vpc_arguments.database_subnet_tags
  create_database_subnet_route_table = local.digiretail_non_prod_vpc_arguments.create_database_subnet_route_table

  tags = var.defaults.tags
}
