# Creates the private EC2 instance used as the database tier.
# It is placed in the private subnet and does not receive a public IP.
resource "aws_instance" "db" {
  ami                         = var.db_ami_id
  instance_type               = var.db_instance_type
  subnet_id                   = aws_subnet.private_db.id
  vpc_security_group_ids      = [aws_security_group.db.id]
  associate_public_ip_address = false

  tags = merge(local.tags, {
    Name = var.db_name
    Tier = "database"
  })
}
