# Blockers Log (Template)

Use this format in your README or project board for each blocker:

## Blocker: <short title>
- Issue: What failed?
- Reason: Why it failed?
- Solution: What fixed it?
- Prevention: What to document or automate next time?

Examples:
- `InvalidClientTokenId`: expired/incorrect AWS credentials -> refresh keys/profile and verify with `aws sts get-caller-identity`
- `NoCredentialProviders`: Terraform could not find AWS creds -> set `AWS_PROFILE` or env vars
- ALB health check failing: app not listening on expected port/path -> verify user data and health check settings

