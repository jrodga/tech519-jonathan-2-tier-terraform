# Two-Tier App Deployment with Terraform (AWS)

## Overview

This project deploys a **two-tier application architecture** on AWS using Terraform with:

- A **custom VPC**
- **Application Load Balancer (ALB)**
- **Auto Scaling Group (ASG)** for the app tier
- **Security groups** with least-privilege access
- **EC2 app instances**
- **Private EC2 database instance** (no public IP)
- **Remote Terraform state in S3** for team collaboration

The app tier is highly available across **two Availability Zones**. The database tier is private and reachable only from the app tier.

## What This Project Covers (Assignment Requirements)

- Terraform scripts for AWS infrastructure
- High availability and scalability (ALB + ASG)
- Team collaboration setup (remote state)
- README with setup + user guide
- Architecture and pipeline diagrams
- Contribution guidelines
- Blockers template and lessons learned sections
- Project board template for task management

This is a clean, assignment-ready Terraform project built from scratch, with separate files for networking, security, compute, load balancing, scaling, outputs, and documentation.

## Project Structure

```text
terraform-two-tier-ha-aws/
├── bootstrap/
│   ├── versions.tf
│   ├── providers.tf
│   ├── variables.tf
│   ├── main.tf
│   └── outputs.tf
├── backend.tf
├── providers.tf
├── versions.tf
├── variables.tf
├── locals.tf
├── networking.tf
├── security_groups.tf
├── db.tf
├── launch_template.tf
├── alb.tf
├── asg.tf
├── outputs.tf
├── terraform.tfvars
├── CONTRIBUTING.md
├── user_data/
│   └── app.sh.tftpl
└── docs/
    ├── architecture-and-pipeline.md
    ├── blockers-template.md
    └── project-board.md
```

## Architecture (Diagram)

```text
                         ┌────────────────────────────┐
                         │        User Browser        │
                         │       (HTTP Client)        │
                         └─────────────┬──────────────┘
                                       │ HTTP :80
                                       ▼
                         ┌────────────────────────────┐
                         │ Application Load Balancer  │
                         │        (Public ALB)        │
                         └─────────────┬──────────────┘
                                       │ forwards traffic
                                       ▼
                     ┌──────────────────────────────────────┐
                     │       Auto Scaling Group (ASG)       │
                     │   Manages app instances across AZs   │
                     └──────────────┬──────────────┬─────────┘
                                    │              │
                         AZ1 app    │              │    AZ2 app
                                    ▼              ▼
                    ┌──────────────────┐  ┌──────────────────┐
                    │   EC2 App Node   │  │   EC2 App Node   │
                    │   Public Subnet  │  │   Public Subnet  │
                    └─────────┬────────┘  └─────────┬────────┘
                              │                     │
                              │ MongoDB :27017      │ MongoDB :27017
                              └──────────┬──────────┘
                                         ▼
                         ┌────────────────────────────┐
                         │       EC2 DB Instance      │
                         │  Private Subnet (No Public │
                         │            IP)             │
                         └────────────────────────────┘
```

## Delivery / Collaboration Pipeline (Diagram)

```text
                         ┌────────────────────────────┐
                         │         Developer          │
                         │   (Terraform changes/docs) │
                         └─────────────┬──────────────┘
                                       │ git push / PR
                                       ▼
                         ┌────────────────────────────┐
                         │         GitHub Repo        │
                         │   Branch + Pull Request    │
                         └─────────────┬──────────────┘
                                       │ triggers checks
                                       ▼
                         ┌────────────────────────────┐
                         │       CI Validation        │
                         │   fmt / validate / plan    │
                         └─────────────┬──────────────┘
                                       │ review + approve
                                       ▼
                         ┌────────────────────────────┐
                         │      Terraform Apply       │
                         │   (local or CI runner)     │
                         └───────┬──────────┬─────────┘
                                 │          │
                      writes state│          │creates/updates
                                 ▼          ▼
                    ┌──────────────────┐  ┌──────────────────┐
                    │   S3 Remote State │  │   AWS Resources   │
                    │ terraform.tfstate │  │ VPC/ALB/ASG/EC2   │
                    └──────────────────┘  └──────────────────┘
```

## Prerequisites

- AWS account
- Terraform `>= 1.5`
- AWS CLI configured
- Optional: an EC2 key pair (for SSH)

## Check AWS Credentials Before Terraform

Quick check (recommended before every `plan`/`apply`):

```bash
aws sts get-caller-identity
```

- `aws sts get-caller-identity`: checks whether your current AWS credentials are valid and shows which AWS identity Terraform will likely use.

If you use named profiles:

```bash
aws sts get-caller-identity --profile your-profile
```

- `--profile your-profile`: tells AWS CLI to use a specific profile from `~/.aws/config` / `~/.aws/credentials`.

If it fails, your keys may be expired/incorrect, or Terraform may be using a different credential source.

## Remote State (S3 Only) Setup for Team Collaboration

This project uses a **partial backend config** in `backend.tf` and expects real S3 values at init time.

### Automated bucket creation with Terraform bootstrap

Use the included `bootstrap/` Terraform config to create the S3 bucket for remote state.

1. Create the remote state bucket (one-time):

```bash
cd bootstrap
terraform init
terraform apply -var='state_bucket_name=your-terraform-state-bucket'
```

- This creates a private S3 bucket with versioning + encryption enabled for Terraform state.
- You provide the bucket name using `state_bucket_name` (it must be globally unique in AWS S3).

Alternative (recommended for repeatability): create `bootstrap/terraform.tfvars`:

```hcl
state_bucket_name = "your-terraform-state-bucket"
aws_region        = "eu-west-1"
state_key         = "two-tier-ha/dev/terraform.tfstate"
```

Then run:

```bash
terraform apply
```

2. Generate `backend.hcl` automatically from bootstrap outputs:

```bash
terraform output -raw backend_hcl > ../backend.hcl
cd ..
```

- `terraform output -raw backend_hcl`: prints a ready-to-use backend config.
- `> ../backend.hcl`: saves it in the main project folder so `terraform init` can use it.

3. Initialize the main project with the generated backend config:

```bash
terraform init -backend-config=backend.hcl
```

Important:

- This setup is **S3 only** because you do not have DynamoDB permissions.
- Without a lock table, avoid running `terraform apply` from multiple machines at the same time.

### Bootstrap / Backend Screenshots

Bootstrap init/apply:

![Bootstrap terraform init/apply](screenhots/terraform-init-in-boostrap.png)

S3 bucket created for remote state:

![S3 state bucket](screenhots/bucket.png)

Generated backend config / backend setup:

![Backend config](screenhots/backend.png)

Reconfiguring/moving backend state:

![Moving backend state](screenhots/moving-bak-end.png)

## Setup Instructions

1. Edit `terraform.tfvars` in the project root.

- `terraform.tfvars`: Terraform automatically reads this file for variable values, so you do not need to pass each variable manually.

2. Update at minimum:

- `key_name`
- `allowed_ssh_cidr`
- `aws_region` (if needed)

Optional but recommended:

- `project_name`

3. Run Terraform:

```bash
terraform fmt -recursive
terraform init -backend-config=backend.hcl
terraform validate
terraform plan
terraform apply
```

- `terraform fmt -recursive`: formats Terraform files in the current folder and subfolders. We use it to keep code clean and consistent.
- `terraform init -backend-config=backend.hcl`: initializes Terraform, downloads providers, and configures the S3 backend using values from `backend.hcl`.
- `terraform validate`: checks the Terraform configuration for syntax and structural errors before deployment.
![Terraform validate](screenhots/validate.png)
- `terraform plan`: previews what Terraform will create, change, or destroy without making changes yet.
- `terraform apply`: applies the planned changes and creates/updates resources in AWS.

## User Guide

After `terraform apply`, Terraform outputs:

- `alb_dns_name`: the public DNS for your app
- `db_private_ip`: private IP used by the app tier user data

Open the ALB DNS in a browser:

```bash
http://<alb_dns_name>
```

You should see the Sparta app served through Nginx on the app EC2 instances.

Example app screenshot:

![Sparta app working](screenhots/app-working.png)

### How to Check the App Is Working

1. Confirm the ALB is reachable in your browser
- Open `http://<alb_dns_name>`
- If it loads the Sparta app page, the ALB -> app tier path is working

2. Check target health in AWS Console
- Go to `EC2 > Target Groups > <your target group> > Targets`
- Instances should show `healthy`
- If they are `unhealthy`, review the health check error message (timeout, 502, connection refused, etc.)

3. (Optional) SSH into an app instance for troubleshooting
- Check Nginx:
```bash
sudo systemctl status nginx
curl -I http://127.0.0.1
```
- Check the Node app / PM2:
```bash
pm2 list
curl -I http://127.0.0.1:3000
```
- Check user data startup logs if the app did not start:
```bash
sudo tail -n 200 /var/log/cloud-init-output.log
```

4. Confirm the DB connection variable was set
- The app user data sets:
- `DB_HOST=mongodb://<db_private_ip>:27017/posts`
- If the app starts but fails to load data, check PM2 logs:
```bash
pm2 logs sparta-app --lines 100
```

If your app includes the posts page/DB integration, confirm it also loads correctly:

![Posts page working](screenhots/posts-working.png)

## AWS Console Screenshots

Load balancer:

![Load balancer](screenhots/load-balancer.png)

Auto Scaling Group:

![Auto Scaling Group](screenhots/auto-scalin-group.png)

Security groups:

![Security groups](screenhots/security-groups.png)

Terraform validation:



## Security Design

- **ALB security group**: allows inbound HTTP from the internet
- **App security group**: allows HTTP only from the ALB SG and SSH from `allowed_ssh_cidr`
- **DB security group**: allows MongoDB port `27017` only from app instances
- **DB EC2**: deployed without a public IP in a private subnet

## Scalability and High Availability

- **ASG** spreads app instances across two public subnets / AZs
- **ALB** routes traffic only to healthy instances
- **Target tracking policy** scales based on average CPU utilization
- **Health checks** help replace unhealthy app instances automatically

## Contribution Guidelines

`CONTRIBUTING.md` is the team workflow document for this project.
It tells contributors how to create branches, prepare Terraform changes, and open pull requests safely.

What to include/follow from `CONTRIBUTING.md` when contributing:

- Create a feature branch (for example: `feature/update-alb-healthcheck`)
- Keep the change focused (infra, docs, or CI)
- Run `terraform fmt -recursive`
- Run `terraform validate`
- Attach or paste `terraform plan` output in the PR
- Do not commit local state files (`terraform.tfstate*`)
- Update `README.md` if the setup/workflow changes
- Check security groups still follow least privilege

Use `CONTRIBUTING.md` as the checklist before opening a PR.

## Project Management (Board)

Use `docs/project-board.md` as a template for GitHub Projects / Trello / Jira task setup.

## Blockers (Suggested Format)

Use `docs/blockers-template.md` and record each blocker using:

- Issue
- Reason
- Solution
- Prevention

## What I Learned (Suggested Section - Customize)

- How to structure Terraform across multiple files by responsibility
- Why remote state is required for team collaboration
- How ALB + ASG improve resilience and scaling
- How security groups enforce tier separation

## Benefits I Saw Personally (Suggested Section - Customize)

- Faster repeatable deployments compared with console clicks
- Easier debugging because infrastructure changes are versioned
- Better collaboration because everyone uses the same state + code review flow
- Confidence to rebuild environments consistently

## Clean Up

```bash
terraform destroy
```

## Notes

- This template intentionally keeps the DB tier as an EC2 instance (to match the assignment wording).
- Remote state is configured for **S3 only** (no DynamoDB table required).
- Without DynamoDB locking, coordinate applies carefully when working as a team.
- If you want production-ready DB operations, switch the DB tier to Amazon RDS in a future iteration.
