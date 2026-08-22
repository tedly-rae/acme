resource "aws_cloudformation_stack_set" "cloudwatch_exporter_stackset" {
  name = "cloudwatch-exporter-stackset"

  # administration_role_arn = "arn:aws:iam::${local.account_id}:role/AWSServiceRoleForCloudFormationStackSetsOrgAdmin"
  # execution_role_name     = "AWSCloudFormationStackSetExecutionRole"
  permission_model = "SERVICE_MANAGED"

  parameters = {
    SharedServicesAccountId = local.shared_services_account_id
  }

  template_body = file("./policies/stacksets/cloudwatch_exporter_stackset.yaml")

  capabilities = ["CAPABILITY_NAMED_IAM"]
  auto_deployment {
    enabled                          = true
    retain_stacks_on_account_removal = false
  }


  tags = local.tags
}

resource "aws_cloudformation_stack_set_instance" "cloudwatch_exporter_instance" {

  stack_set_name = aws_cloudformation_stack_set.cloudwatch_exporter_stackset.name
  deployment_targets {
    organizational_unit_ids = [local.root_id]
  }
  region = local.region
}
