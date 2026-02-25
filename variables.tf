# Centralized input variables for naming, networking, instance sizing, AMIs, and scaling.
variable "project_name" {
  description = "Prefix used for resource names and tags"
  type        = string
  default     = "519-jonathan"
}

variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "eu-west-1"
}

variable "key_name" {
  description = "Optional EC2 key pair for SSH access"
  type        = string
  default     = "tech518-jonathan-key-pair"
}

variable "app_instance_type" {
  description = "EC2 instance type for application servers"
  type        = string
  default     = "t3.micro"
}

variable "app_ami_id" {
  type        = string
  description = "AMI ID used for application EC2 instances"
  default     = "ami-0246312b3fe1e4ce6"
}

variable "app_name" {
  description = "Display/name tag for application EC2 instances"
  type        = string
  default     = "sparta-app"
}

variable "db_instance_type" {
  description = "EC2 instance type for database server"
  type        = string
  default     = "t3.micro"
}

variable "db_ami_id" {
  type        = string
  description = "AMI ID used for database EC2 instance"
  default     = "ami-07753428b0d7737fb"
}

variable "db_name" {
  description = "Name tag for the database EC2 instance"
  type        = string
  default     = "mongodb"
}

variable "allowed_ssh_cidr" {
  description = "CIDR allowed to SSH to application instances"
  type        = string
  default     = "0.0.0.0/0"
}

variable "app_port" {
  description = "HTTP port served by the app instances"
  type        = number
  default     = 80
}

variable "vpc_cidr" {
  description = "CIDR for the custom VPC"
  type        = string
  default     = "10.42.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "Two public subnet CIDRs for the ALB + ASG"
  type        = list(string)
  default     = ["10.42.1.0/24", "10.42.2.0/24"]
}

variable "private_db_subnet_cidr" {
  description = "Private subnet CIDR for the database EC2 instance"
  type        = string
  default     = "10.42.10.0/24"
}

variable "asg_min_size" {
  description = "Minimum number of application instances"
  type        = number
  default     = 2
}

variable "asg_max_size" {
  description = "Maximum number of application instances"
  type        = number
  default     = 4
}

variable "asg_desired_capacity" {
  description = "Desired number of application instances"
  type        = number
  default     = 2
}

variable "health_check_path" {
  description = "ALB target group health check path"
  type        = string
  default     = "/"
}

variable "common_tags" {
  description = "Common tags applied to resources"
  type        = map(string)
  default = {
    ManagedBy = "Terraform"
    Project   = "TwoTierHA"
  }
}
