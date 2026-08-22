################################################################################
# General
################################################################################

variable "region" {
  description = "The default AWS Region for resources provisioned"
  type        = string
  default     = "ap-southeast-1"
}

variable "defaults" {
  description = "A list of default tagging for all AWS resources"
  type        = any
  default = {
    tags = {
      "project" = "ldz",
      "account" = "network",
    }
  }
}

################################################################################
# Virtual Private Cloud
################################################################################

variable "vpcs" {
  description = "A list of virtual private clouds"
  type        = any
}

################################################################################
# Network Firewall Rule Group
################################################################################

variable "nfw_rule_groups" {
  description = "A list of network firewall rule groups"
  type        = any
}