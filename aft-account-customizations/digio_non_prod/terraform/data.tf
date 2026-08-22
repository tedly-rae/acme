data "aws_caller_identity" "current" {
  provider = aws.digio_non_prod_account
}