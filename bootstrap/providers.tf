# AWS provider for the bootstrap stack (creates the S3 state bucket).
provider "aws" {
  region = var.aws_region
}
