################################################################################
# Service Control Policy
################################################################################

resource "aws_organizations_policy" "this" {
  name        = var.scp_name
  description = var.scp_desc
  content     = file(var.json_file)

  tags = var.tags
}

################################################################################
# Attach SCP to Organization Units
################################################################################

resource "aws_organizations_policy_attachment" "this" {
  for_each  = toset(var.ou_list)
  policy_id = aws_organizations_policy.this.id
  target_id = each.value
}