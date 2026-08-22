################################################################################
# Network Firewall CloudWatch Log Group
################################################################################

resource "aws_cloudwatch_log_group" "nfw_flow_log_group" {
  name              = "acme-ldz-network-nfw-flow-log-group"
  skip_destroy      = true
  retention_in_days = 7

  tags = var.defaults.tags
}

resource "aws_cloudwatch_log_group" "nfw_alert_log_group" {
  name              = "acme-ldz-network-nfw-alert-log-group"
  skip_destroy      = true
  retention_in_days = 7

  tags = var.defaults.tags
}

################################################################################
# Network Firewall
################################################################################

locals {
  nfws_arguments = [
    {
      # Firewall
      name        = "acme-ldz-network-nfw"
      description = "The Network Firewall for filtering the Source IPs"

      delete_protection                 = true
      subnet_change_protection          = true
      firewall_policy_change_protection = false

      vpc_id = module.vpcs["acme-ldz-network-vpc-inspection"].vpc_id
      subnet_mapping = {
        subnet1 = {
          subnet_id       = module.vpcs["acme-ldz-network-vpc-inspection"].private_subnets[0]
          ip_address_type = "IPV4"
        }
        subnet2 = {
          subnet_id       = module.vpcs["acme-ldz-network-vpc-inspection"].private_subnets[1]
          ip_address_type = "IPV4"
        }
      }

      # Logging configuration
      create_logging_configuration = true
      logging_configuration_destination_config = [
        {
          log_destination = {
            logGroup = aws_cloudwatch_log_group.nfw_flow_log_group.name
          }
          log_destination_type = "CloudWatchLogs"
          log_type             = "FLOW"
        },
        {
          log_destination = {
            logGroup = aws_cloudwatch_log_group.nfw_alert_log_group.name
          }
          log_destination_type = "CloudWatchLogs"
          log_type             = "ALERT"
        }
      ]

      # Policy
      policy_name        = "acme-ldz-network-nfw-policy"
      policy_description = "The Network Firewall Policy for filtering the Source IPs"

      policy_stateless_default_actions          = ["aws:forward_to_sfe"]
      policy_stateless_fragment_default_actions = ["aws:forward_to_sfe"]
      policy_stateless_rule_group_reference = {
        bypass_rules = {
          priority     = 1
          resource_arn = module.network_firewall_rule_groups["bypass-sharedsvc-cidr"].arn
        }
      }

      policy_stateful_engine_options = {
        rule_order = "STRICT_ORDER"
      }
      policy_stateful_default_actions = ["aws:drop_established", "aws:alert_established"]
      policy_stateful_rule_group_reference = {
        domain_rules = {
          priority     = 1
          resource_arn = module.network_firewall_rule_groups["allow-domain-list"].arn
        }
        workloads_rules = {
          priority     = 2
          resource_arn = module.network_firewall_rule_groups["allow-workloads-traffic"].arn
        }
        digio_rules = {
          priority     = 3
          resource_arn = module.network_firewall_rule_groups["allow-digio-traffic"].arn
        }
      }
    }
  ]
}

module "network_firewall" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-network-firewall?ref=main"

  for_each = { for record in local.nfws_arguments : record.name => record }

  # Firewall
  name        = each.value.name
  description = each.value.description

  delete_protection                 = each.value.delete_protection
  subnet_change_protection          = each.value.subnet_change_protection
  firewall_policy_change_protection = each.value.firewall_policy_change_protection

  vpc_id         = each.value.vpc_id
  subnet_mapping = each.value.subnet_mapping

  # Logging configuration
  create_logging_configuration             = each.value.create_logging_configuration
  logging_configuration_destination_config = each.value.logging_configuration_destination_config

  # Policy
  policy_name        = each.value.policy_name
  policy_description = each.value.policy_description

  policy_stateless_default_actions          = each.value.policy_stateless_default_actions
  policy_stateless_fragment_default_actions = each.value.policy_stateless_fragment_default_actions
  policy_stateless_rule_group_reference     = each.value.policy_stateless_rule_group_reference

  policy_stateful_engine_options       = each.value.policy_stateful_engine_options
  policy_stateful_default_actions      = each.value.policy_stateful_default_actions
  policy_stateful_rule_group_reference = each.value.policy_stateful_rule_group_reference

  tags = var.defaults.tags
}

################################################################################
# Network Firewall Endpoint IDs
################################################################################

locals {
  # Create a map of AZ to endpoint ID for NFW
  nfw_endpoints = {
    for sync_state in flatten([for nfw in module.network_firewall : nfw.status[0].sync_states]) :
    sync_state.availability_zone => sync_state.attachment[0].endpoint_id
  }
}

################################################################################
# Network Firewall Rule Group
################################################################################

locals {
  nfw_rule_groups_arguments = flatten([
    for nfw_rule_group in var.nfw_rule_groups :
    {
      name : nfw_rule_group.name
      description : nfw_rule_group.description
      type : nfw_rule_group.type
      capacity : nfw_rule_group.capacity
      rule_group : nfw_rule_group.rule_group
    }
  ])
}

module "network_firewall_rule_groups" {
  source = "git::https://bitbucket.org/acme-software/tf-private-module//terraform-aws-network-firewall/modules/rule-group?ref=main"

  for_each = { for record in local.nfw_rule_groups_arguments : record.name => record }

  name        = each.value.name
  description = each.value.description
  type        = each.value.type
  capacity    = each.value.capacity
  rule_group  = each.value.rule_group

  tags = var.defaults.tags
}