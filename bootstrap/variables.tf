# Inputs for the bootstrap stack that creates the Terraform state bucket.
variable "aws_region" {
  description = "AWS region where the Terraform state S3 bucket will be created"
  type        = string
  default     = "eu-west-1"
}

variable "project_name" {
  description = "Project prefix used for tagging the state bucket"
  type        = string
  default     = "519-jonathan"
}

variable "state_bucket_name" {
  description = "Required S3 bucket name for Terraform state (must be globally unique)"
  type        = string
  nullable    = false

  validation {
    condition     = length(trimspace(var.state_bucket_name)) > 0
    error_message = "state_bucket_name is required and cannot be empty."
  }
}

variable "state_key" {
  description = "Path/key for the Terraform state object inside the S3 bucket"
  type        = string
  default     = "two-tier-ha/dev/terraform.tfstate"
}

variable "force_destroy_state_bucket" {
  description = "Allow Terraform to delete the state bucket even if it contains files (normally false)"
  type        = bool
  default     = false
}
