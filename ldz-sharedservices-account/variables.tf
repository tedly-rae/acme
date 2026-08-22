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
      "account" = "sharedservices",
    }
  }
}

variable "network_account_defaults" {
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
# Network Account ID
################################################################################

variable "network_account_id" {
  description = "AWS Account ID for Network"
  type        = string
  default     = "555555555555"
}