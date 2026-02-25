# Looks up available AZs and builds reusable local values (AZ list and merged tags).
data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  azs = slice(data.aws_availability_zones.available.names, 0, 2)

  tags = merge(
    var.common_tags,
    {
      NamePrefix = var.project_name
    }
  )
}
