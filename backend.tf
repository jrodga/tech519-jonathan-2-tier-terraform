# Configures remote Terraform state in S3.
# Backend settings (bucket/key/region/etc.) are supplied during `terraform init`.
terraform {
  backend "s3" {}
}
