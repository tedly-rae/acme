data "aws_caller_identity" "current" {
  provider = aws.digifact_prod_account
}