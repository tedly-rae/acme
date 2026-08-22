################################################################################
# Route 53 Private Hosted Zones VPC Association - Prod
################################################################################

data "aws_route53_zone" "prod_shared_zones" {
  provider = aws.sharedsvc_account

  for_each = toset(local.prod_hosted_zones)

  name         = each.value
  private_zone = true
}

locals {
  # Define the list of hosted zones
  prod_hosted_zones = [
    "ssm.ap-southeast-1.amazonaws.com",
    "ssmmessages.ap-southeast-1.amazonaws.com",
    "ec2messages.ap-southeast-1.amazonaws.com",
    "sts.ap-southeast-1.amazonaws.com",
    "kms.ap-southeast-1.amazonaws.com",
    "api.ecr.ap-southeast-1.amazonaws.com",
    "dkr.ecr.ap-southeast-1.amazonaws.com",
    "sqs.ap-southeast-1.amazonaws.com",
    "secretsmanager.ap-southeast-1.amazonaws.com",
    "monitoring.ap-southeast-1.amazonaws.com"
  ]

  # Define VPCs with their specific provider configurations
  prod_vpc_configs = {
    digiretail_prod = {
      vpc_id    = module.digiretail_prod_vpc.vpc_id
      r53_owner = "aws.sharedsvc_account"
      vpc_owner = "aws.digiretail_prod_account"
    }
  }

  # Create zone-vpc associations per VPC, filtering out null configs
  prod_zone_vpc_associations = {
    for vpc_name, vpc in local.prod_vpc_configs : vpc_name => {
      for zone in local.prod_hosted_zones : "${vpc_name}-${replace(zone, ".", "-")}" => {
        zone_id = data.aws_route53_zone.prod_shared_zones[zone].zone_id # Updated to use data source
        vpc_id  = vpc.vpc_id
      }
    }
  }
}

module "zone_cross_account_vpc_association_digiretail_prod" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-route53/modules/zone-cross-account-vpc-association"

  providers = {
    aws.r53_owner = aws.sharedsvc_account
    aws.vpc_owner = aws.digiretail_prod_account
  }

  zone_vpc_associations = local.prod_zone_vpc_associations["digiretail_prod"]
}

################################################################################
# Route 53 Private Hosted Zones VPC Association - DR
################################################################################

data "aws_route53_zone" "dr_shared_zones" {
  provider = aws.dr_sharedsvc_account

  for_each = var.enable_dr ? toset(local.dr_hosted_zones) : []

  name         = each.value
  private_zone = true
}

locals {
  # Define the list of hosted zones
  dr_hosted_zones = [
    "ssm.ap-southeast-5.amazonaws.com",
    "ssmmessages.ap-southeast-5.amazonaws.com",
    "ec2messages.ap-southeast-5.amazonaws.com",
    "sts.ap-southeast-5.amazonaws.com",
    "kms.ap-southeast-5.amazonaws.com",
    "api.ecr.ap-southeast-5.amazonaws.com",
    "dkr.ecr.ap-southeast-5.amazonaws.com",
    "sqs.ap-southeast-5.amazonaws.com",
    "secretsmanager.ap-southeast-5.amazonaws.com",
    "monitoring.ap-southeast-5.amazonaws.com"
  ]

  # Define VPCs with their specific provider configurations
  dr_vpc_configs = var.enable_dr ? {
    digiretail_dr = {
      vpc_id    = module.digiretail_dr_vpc[0].vpc_id
      r53_owner = "aws.dr_sharedsvc_account"
      vpc_owner = "aws.digiretail_dr_account"
    }
  } : {}

  # Create zone-vpc associations per VPC, filtering out null configs
  dr_zone_vpc_associations = var.enable_dr ? {
    for vpc_name, vpc in local.dr_vpc_configs : vpc_name => {
      for zone in local.dr_hosted_zones : "${vpc_name}-${replace(zone, ".", "-")}" => {
        zone_id = data.aws_route53_zone.dr_shared_zones[zone].zone_id # Updated to use data source
        vpc_id  = vpc.vpc_id
      }
    }
  } : {}
}

module "zone_cross_account_vpc_association_digiretail_dr" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-route53/modules/zone-cross-account-vpc-association"

  count = var.enable_dr ? 1 : 0

  providers = {
    aws.r53_owner = aws.dr_sharedsvc_account
    aws.vpc_owner = aws.digiretail_dr_account
  }

  zone_vpc_associations = local.dr_zone_vpc_associations["digiretail_dr"]
}