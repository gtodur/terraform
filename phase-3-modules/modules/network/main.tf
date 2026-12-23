# The default VPC every account has. A real VPC + subnets comes in Phase 4 (community module).
data "aws_vpc" "default" {
  default = true
}

resource "aws_security_group" "app" {
  name_prefix = "${var.name_prefix}-app-"
  description = "App security group"
  vpc_id      = data.aws_vpc.default.id
  tags        = var.tags

  # A security group attached to an instance can't be deleted. With the default order (destroy, then
  # create) a forced replacement would hang. This builds the new SG first, moves the instance over,
  # then deletes the old one. It only works because name_prefix gives the new SG a different name.
  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "app" {
  security_group_id = aws_security_group.app.id
  cidr_ipv4         = data.aws_vpc.default.cidr_block
  ip_protocol       = "tcp"
  from_port         = var.app_port
  to_port           = var.app_port
}
