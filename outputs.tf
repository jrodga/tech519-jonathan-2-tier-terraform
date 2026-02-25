# Exposes the main values you need after apply (ALB endpoint, DB IP, and VPC ID).
output "alb_dns_name" {
  description = "Public DNS of the application load balancer"
  value       = aws_lb.app.dns_name
}

output "db_private_ip" {
  description = "Private IP of the database instance"
  value       = aws_instance.db.private_ip
}

output "vpc_id" {
  description = "Created VPC ID"
  value       = aws_vpc.main.id
}
