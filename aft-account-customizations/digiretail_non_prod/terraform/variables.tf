variable "defaults" {
  description = "A list of default tagging for all AWS resources"
  type        = any
  default = {
    tags = {
      "project" = "workload",
      "account" = "digiretail-nonprod",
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