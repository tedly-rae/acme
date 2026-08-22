################################################################################
# Route 53 Private Hosted Zones VPC Association
################################################################################

data "aws_route53_zone" "shared_zones" {
  provider = aws.sharedsvc_account

  for_each = toset(local.hosted_zones)

  name         = each.value
  private_zone = true
}

locals {
  # Define the list of hosted zones
  hosted_zones = [
    "sts.ap-southeast-1.amazonaws.com",
    "api.ecr.ap-southeast-1.amazonaws.com",
    "dkr.ecr.ap-southeast-1.amazonaws.com",
    "secretsmanager.ap-southeast-1.amazonaws.com",
    "monitoring.ap-southeast-1.amazonaws.com"
  ]

  # Define VPCs with their specific provider configurations
  vpc_configs = {
    digiretail_non_prod = {
      vpc_id    = module.digiretail_non_prod_vpc.vpc_id
      r53_owner = "aws.sharedsvc_account"
      vpc_owner = "aws.digiretail_non_prod_account"
    }
  }

  # Create zone-vpc associations per VPC
  zone_vpc_associations = {
    for vpc_name, vpc in local.vpc_configs : vpc_name => {
      for zone in local.hosted_zones : "${vpc_name}-${replace(zone, ".", "-")}" => {
        zone_id = data.aws_route53_zone.shared_zones[zone].zone_id # Updated to use data source
        vpc_id  = vpc.vpc_id
      }
    }
  }
}

module "zone_cross_account_vpc_association_digiretail" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-route53/modules/zone-cross-account-vpc-association"

  providers = {
    aws.r53_owner = aws.sharedsvc_account
    aws.vpc_owner = aws.digiretail_non_prod_account
  }

  zone_vpc_associations = local.zone_vpc_associations["digiretail_non_prod"]
}