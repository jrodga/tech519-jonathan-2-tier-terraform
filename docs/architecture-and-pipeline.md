# Architecture and Pipeline Diagrams (ASCII)

## Architecture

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

## Pipeline (Team Collaboration)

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
