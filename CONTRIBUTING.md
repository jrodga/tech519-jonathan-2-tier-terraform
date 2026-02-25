# Contributing Guidelines

## Branching
- Create a feature branch from `main`: `feature/<short-name>`
- Keep changes focused (infrastructure, docs, or CI)
- Open a pull request with `terraform plan` output attached

## Code Standards
- Run `terraform fmt -recursive`
- Run `terraform validate`
- Use variables instead of hardcoded values
- Tag all resources consistently

## Pull Request Checklist
- Backend state configuration is not hardcoded with secrets
- No local `terraform.tfstate` files are committed
- README updated for any workflow changes
- Security groups follow least privilege

## Review Expectations
- At least one reviewer checks Terraform plan for destructive changes
- Confirm S3 remote state backend config before apply in shared environments
