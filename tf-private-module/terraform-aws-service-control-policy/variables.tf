################################################################################
# Service Control Policy
################################################################################

variable "scp_name" {
  description = "The friendly name to assign to the policy"
  type        = string
}

variable "scp_desc" {
  description = "A description to assign to the policy"
  type        = string
}

variable "json_file" {
  description = "The policy content to add to the new policy"
  type        = string
}

variable "tags" {
  description = "A map of tags to add to all resources"
  type        = map(string)
  default     = {}
}

################################################################################
# Attach SCP to Organization Units
################################################################################

variable "ou_list" {
  description = "The unique identifier (ID) of the root, organizational unit, or account number that you want to attach the policy to"
  type        = list(string)
}