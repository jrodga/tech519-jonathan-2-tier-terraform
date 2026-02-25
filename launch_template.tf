# Defines the launch template for app EC2 instances used by the Auto Scaling Group.
# User data is rendered from a template and receives the DB private IP and app port.
resource "aws_launch_template" "app" {
  name_prefix   = "${var.project_name}-app-"
  image_id      = var.app_ami_id
  instance_type = var.app_instance_type
  key_name      = var.key_name

  vpc_security_group_ids = [aws_security_group.app.id]

  # EC2 launch templates expect base64-encoded user data.
  user_data = base64encode(
    templatefile("${path.module}/user_data/app.sh.tftpl", {
      app_port      = var.app_port
      db_private_ip = aws_instance.db.private_ip
      project_name  = var.app_name
    })
  )

  # These tags apply to EC2 instances launched from the template.
  tag_specifications {
    resource_type = "instance"

    tags = merge(local.tags, {
      Name = var.app_name
      Tier = "application"
    })
  }
}
