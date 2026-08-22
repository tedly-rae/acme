################################################################################
# General - Prod
################################################################################

variable "defaults" {
  description = "A list of default tagging for all AWS resources"
  type        = any
  default = {
    tags = {
      "project" = "workload",
      "account" = "digiretail-prod",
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
# General - DR
################################################################################

variable "dr_defaults" {
  description = "A list of default tagging for all AWS resources of the DR environment"
  type        = any
  default = {
    tags = {
      "project"     = "workload",
      "account"     = "digiretail-prod",
      "environment" = "dr",
    }
  }
}

variable "dr_network_account_defaults" {
  description = "A list of default tagging for all AWS resources of the DR environment"
  type        = any
  default = {
    tags = {
      "project"     = "ldz",
      "account"     = "network",
      "environment" = "dr",
    }
  }
}

variable "enable_dr" {
  description = "Flag to enable/disable DR environment"
  type        = bool
  default     = false
}