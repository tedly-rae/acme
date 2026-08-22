################################################################################
# VPC Endpoint Data Sources
################################################################################

locals {
  endpoint_services = {
    api_ecr  = "com.amazonaws.ap-southeast-1.ecr.api"
    dkr_ecr  = "com.amazonaws.ap-southeast-1.ecr.dkr"
    sts      = "com.amazonaws.ap-southeast-1.sts"
    s3       = "com.amazonaws.ap-southeast-1.s3"
    dynamodb = "com.amazonaws.ap-southeast-1.dynamodb"
  }
}

data "aws_vpc_endpoint" "endpoints" {
  for_each = local.endpoint_services

  vpc_id       = data.aws_vpc.aft_management_vpc.id
  service_name = each.value
}

################################################################################
# Shared Route 53 Private Hosted Zones
################################################################################

locals {
  # Define the list of hosted zones
  hosted_zones = [
    "sts.ap-southeast-1.amazonaws.com",
    "api.ecr.ap-southeast-1.amazonaws.com",
    "dkr.ecr.ap-southeast-1.amazonaws.com",
    "secretsmanager.ap-southeast-1.amazonaws.com",
    "monitoring.ap-southeast-1.amazonaws.com"
  ]

  # Create the zones map using for expression
  zones = {
    for zone in local.hosted_zones : zone => {
      comment = "${zone} shared private hosted zone"
      vpc = [
        {
          vpc_id = data.aws_vpc.aft_management_vpc.id
        }
      ]
      tags = var.defaults.tags
    }
  }
}

module "zones" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-route53/modules/zones"

  zones = local.zones
}

################################################################################
# Shared Route 53 Private Hosted Zone Records
################################################################################

locals {
  alias_hosted_zone_id = "Z18LLCSTV4NVNL"
}

locals {
  # Define records configuration for each zone
  zone_records = {
    "api.ecr.ap-southeast-1.amazonaws.com" = {
      records = [
        {
          name = ""
          type = "A"
          alias = {
            name    = data.aws_vpc_endpoint.endpoints["api_ecr"].dns_entry[0].dns_name
            zone_id = local.alias_hosted_zone_id
          }
        }
      ]
    }

    "dkr.ecr.ap-southeast-1.amazonaws.com" = {
      records = [
        {
          name = ""
          type = "A"
          alias = {
            name    = data.aws_vpc_endpoint.endpoints["dkr_ecr"].dns_entry[0].dns_name
            zone_id = local.alias_hosted_zone_id
          }
        },
        {
          name = "*"
          type = "A"
          alias = {
            name    = data.aws_vpc_endpoint.endpoints["dkr_ecr"].dns_entry[0].dns_name
            zone_id = local.alias_hosted_zone_id
          }
        }
      ]
    }

    "sts.ap-southeast-1.amazonaws.com" = {
      records = [
        {
          name = ""
          type = "A"
          alias = {
            name    = data.aws_vpc_endpoint.endpoints["sts"].dns_entry[0].dns_name
            zone_id = local.alias_hosted_zone_id
          }
        }
      ]
    }

    "secretsmanager.ap-southeast-1.amazonaws.com" = {
      records = [
        {
          name = ""
          type = "A"
          alias = {
            name    = module.aft_secretsmanager_interface_endpoint.endpoints.secretsmanager.dns_entry[0].dns_name
            zone_id = local.alias_hosted_zone_id
          }
        }
      ]
    }

    "monitoring.ap-southeast-1.amazonaws.com" = {
      records = [
        {
          name = ""
          type = "A"
          alias = {
            name    = module.aft_monitoring_interface_endpoint.endpoints.monitoring.dns_entry[0].dns_name
            zone_id = local.alias_hosted_zone_id
          }
        }
      ]
    }
  }
}

module "zone_records" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-route53/modules/records"

  for_each = local.zone_records

  zone_id = module.zones.route53_zone_zone_id[each.key]
  records = each.value.records

  depends_on = [module.zones]
}

################################################################################
# Shared Route 53 Private Hosted Zones VPC Association
################################################################################

locals {
  # Define the list of hosted zones
  sharedsvc_hosted_zones = [
    "sts.ap-southeast-1.amazonaws.com",
    "api.ecr.ap-southeast-1.amazonaws.com",
    "dkr.ecr.ap-southeast-1.amazonaws.com",
    "secretsmanager.ap-southeast-1.amazonaws.com",
    "monitoring.ap-southeast-1.amazonaws.com"
  ]

  # Define VPCs that need zone associations
  vpc_associations = {
    monitoring_non_prod = module.vpcs["acme-ldz-sharedsvc-vpc-monitoring-non-prod"].vpc_id
    # monitoring_prod     = module.vpcs["acme-ldz-sharedsvc-vpc-monitoring-prod"].vpc_id
    # Add more VPCs as needed
  }

  # Create associations for all combinations of zones and VPCs
  all_vpc_associations = merge([
    for vpc_name, vpc_id in local.vpc_associations : {
      for zone in local.sharedsvc_hosted_zones :
      "${vpc_name}-${replace(zone, ".", "-")}" => {
        zone_id = module.zones.route53_zone_zone_id[zone]
        vpc_id  = vpc_id
      }
    }
  ]...)
}

resource "aws_route53_zone_association" "vpc_associations" {
  for_each = local.all_vpc_associations

  zone_id = each.value.zone_id
  vpc_id  = each.value.vpc_id

  depends_on = [module.zones]
}
