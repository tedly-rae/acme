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
      "account" = "management",
    }
  }
}

################################################################################
# Service Control Policy
################################################################################

variable "ou_names" {
  description = "List of OU names to apply SCP"
  type        = list(string)
}