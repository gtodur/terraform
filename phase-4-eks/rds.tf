# RDS PostgreSQL for the services. Private subnets only, reachable only from the cluster's nodes (and so its pods).

# Which subnets RDS may place the database in. Private ones, so it gets no route from the internet.
resource "aws_db_subnet_group" "db" {
  name_prefix = "${var.cluster_name}-db-"
  subnet_ids  = module.vpc.private_subnets
}

resource "aws_security_group" "db" {
  name_prefix = "${var.cluster_name}-db-"
  description = "PostgreSQL access from EKS nodes only"
  vpc_id      = module.vpc.vpc_id

  lifecycle {
    create_before_destroy = true
  }
}

# The ONLY inbound rule: port 5432 from the nodes' security group (pods use the node SG by default).
# Referencing a security group instead of a CIDR means "whatever nodes exist", with no IP lists to maintain.
resource "aws_vpc_security_group_ingress_rule" "db_from_nodes" {
  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = module.eks.node_security_group_id
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
}

resource "aws_db_instance" "orders" {
  identifier_prefix = "${var.cluster_name}-orders-"
  engine            = "postgres" # version left to the AWS default; pin engine_version for real use
  instance_class    = "db.t4g.micro"
  allocated_storage = 20 # GB

  db_name  = "orders"
  username = "app"

  # AWS generates the master password and keeps it in Secrets Manager. It is never in our code, variables
  # or Terraform state, which is the point. (A password set via `password = ...` WOULD land in state.)
  manage_master_user_password = true

  db_subnet_group_name   = aws_db_subnet_group.db.name
  vpc_security_group_ids = [aws_security_group.db.id]
  publicly_accessible    = false # no public IP; belt and braces on top of private subnets

  # Learning-session settings: let `terraform destroy` finish without a final snapshot or a protection lock.
  # Do NOT copy these into anything that holds data you care about.
  skip_final_snapshot = true
  deletion_protection = false
}
