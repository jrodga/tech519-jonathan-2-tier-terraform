# Configures the AWS provider using the selected deployment region variable.
provider "aws" {
  region = var.aws_region
}
