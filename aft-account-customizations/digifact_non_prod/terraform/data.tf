data "aws_caller_identity" "current" {
  provider = aws.digifact_non_prod_account
}