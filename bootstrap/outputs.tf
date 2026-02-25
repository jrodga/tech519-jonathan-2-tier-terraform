# Outputs values and a ready backend config snippet for the main Terraform project.
output "state_bucket_name" {
  description = "S3 bucket name created for Terraform remote state"
  value       = aws_s3_bucket.terraform_state.bucket
}

output "backend_hcl" {
  description = "Ready-to-save backend.hcl content for the main project"
  value       = <<-EOT
  bucket  = "${aws_s3_bucket.terraform_state.bucket}"
  key     = "${var.state_key}"
  region  = "${var.aws_region}"
  encrypt = true
  EOT
}

output "init_command" {
  description = "Suggested command to initialize the main project backend"
  value       = "terraform init -backend-config=backend.hcl"
}
