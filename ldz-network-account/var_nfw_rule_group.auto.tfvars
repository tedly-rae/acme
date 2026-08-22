################################################################################
# Network Firewall Rule Group
################################################################################

nfw_rule_groups = [
  # Stateless Rule Groups
  {
    name        = "bypass-sharedsvc-cidr"
    description = "Bypass traffic from Shared Services CIDRs and forward others to stateful inspection"
    type        = "STATELESS"
    capacity    = 100
    rule_group = {
      rules_source = {
        stateless_rules_and_custom_actions = {
          stateless_rule = [
            {
              priority = 1
              rule_definition = {
                actions = ["aws:pass"]
                match_attributes = {
                  protocols = []
                  source = [
                    {
                      address_definition = "10.120.0.0/14"
                    }
                  ]
                  destination = [
                    {
                      address_definition = "0.0.0.0/0"
                    }
                  ]
                  source_ports = [
                    {
                      from_port = 0
                      to_port   = 65535
                    }
                  ]
                  destination_ports = [
                    {
                      from_port = 0
                      to_port   = 65535
                    }
                  ]
                }
              }
            },
            {
              priority = 2
              rule_definition = {
                actions = ["aws:pass"]
                match_attributes = {
                  protocols = []
                  source = [
                    {
                      address_definition = "0.0.0.0/0"
                    }
                  ]
                  destination = [
                    {
                      address_definition = "10.120.0.0/14"
                    }
                  ]
                  source_ports = [
                    {
                      from_port = 0
                      to_port   = 65535
                    }
                  ]
                  destination_ports = [
                    {
                      from_port = 0
                      to_port   = 65535
                    }
                  ]
                }
              }
            }
          ]
        }
      }
    }
  },

  # Stateful Rule Groups
  {
    name        = "allow-domain-list"
    description = "Allow outbound HTTP and HTTPS to the list of domains"
    type        = "STATEFUL"
    capacity    = 100
    rule_group = {
      stateful_rule_options = {
        rule_order = "STRICT_ORDER"
      }
      rule_variables = {
        ip_sets = [
          {
            key = "HOME_NET"
            ip_set = {
              definition = [
                "10.130.5.0/25",
                "10.100.0.0/14",
                "10.110.0.0/14"
              ]
            }
          }
        ]
      }
      rules_source = {
        rules_source_list = {
          generated_rules_type = "ALLOWLIST"
          target_types         = ["HTTP_HOST", "TLS_SNI"]
          targets = [
            ".amazonaws.com", ".amazon.com",
            ".acme-legacy.net", ".acme.com.vn",
            ".cloudfront.net",
            ".ap10.hana.ondemand.com",
            ".docker.com", ".docker.io", ".ecr.aws",
            ".microsoftonline.com", ".microsoft.com",
            ".googleapis.com",
            ".infobip.com",
            ".us.sentry.io"
          ]
        }
      }
    }
  },
  {
    name        = "allow-workloads-traffic"
    description = "Allow inbound HTTP and HTTPS to the list of Workload CIDRs"
    type        = "STATEFUL"
    capacity    = 100
    rule_group = {
      stateful_rule_options = {
        rule_order = "STRICT_ORDER"
      }
      rule_variables = {
        ip_sets = [
          {
            key = "HOME_NET"
            ip_set = {
              definition = [
                "10.100.0.0/14",
                "10.110.0.0/14"
              ]
            }
          }
        ]
      }
      rules_source = {
        rules_string = <<-EOT
            pass tcp any any -> $HOME_NET [80,443] (msg:"Allow inbound HTTP and HTTPS to the list of Workload CIDRs"; flow:established,to_server; sid:1;)
          EOT
      }
    }
  },
  {
    name        = "allow-digio-traffic"
    description = "Allow specified traffic for the DigiO workload"
    type        = "STATEFUL"
    capacity    = 100
    rule_group = {
      stateful_rule_options = {
        rule_order = "STRICT_ORDER"
      }
      rule_variables = {
        ip_sets = [
          {
            key = "HOME_NET"
            ip_set = {
              definition = [
                "10.100.64.0/20",
                "10.110.32.0/20"
              ]
            }
          }
        ]
      }
      rules_source = {
        rules_string = <<-EOT
            pass tcp $HOME_NET any -> any 587 (msg:"Allow SMTP submission from trusted subnets"; flow:established,to_server; sid:1;)
          EOT
      }
    }
  }
]
