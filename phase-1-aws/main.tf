# PROVIDER CONFIG: which region and credentials the AWS provider uses. Nothing else needed here.
provider "aws" {
  region  = var.region
  profile = var.profile
}

locals {
  tags = {
    Project = "terraform-learning"
    Owner   = "guru"
  }
}

# ---------- DATA: read-only lookups (we own none of these) ----------

# The default VPC that every AWS account has. The security group needs a vpc_id.
data "aws_vpc" "default" {
  default = true
}

# Latest Amazon Linux 2023 AMI id in THIS region (AMI ids differ per region, so never hardcode one).
data "aws_ssm_parameter" "ami" {
  name = var.ami_ssm_parameter
}

# ---------- S3 ----------

# bucket_prefix lets AWS append a unique suffix (bucket names are global across all AWS accounts).
# force_destroy lets `terraform destroy` delete the bucket even if it contains objects.
resource "aws_s3_bucket" "data" {
  bucket_prefix = "tf-learning-"
  force_destroy = true
  tags          = local.tags
}

# ---------- Security group ----------

resource "aws_security_group" "app" {
  name_prefix = "tf-learning-app-"
  description = "Learning SG for the demo instance"
  vpc_id      = data.aws_vpc.default.id
  tags        = local.tags
}

# One ingress rule: port 8080, only from inside the VPC (NOT from the internet).
# Terraform removes AWS's default allow-all egress from SGs it creates, so this instance has no outbound rule.
resource "aws_vpc_security_group_ingress_rule" "app_8080" {
  security_group_id = aws_security_group.app.id
  cidr_ipv4         = data.aws_vpc.default.cidr_block
  ip_protocol       = "tcp"
  from_port         = 8080
  to_port           = 8080
}

# ---------- IAM ----------

# The role: WHO may assume it. Here the EC2 service may assume it (the "trust policy").
resource "aws_iam_role" "app" {
  name_prefix = "tf-learning-app-"
  tags        = local.tags

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

# WHAT the role may do: read objects from our one bucket. The reference to the bucket's ARN
# is what makes Terraform create the bucket first.
resource "aws_iam_role_policy" "read_bucket" {
  name = "read-data-bucket"
  role = aws_iam_role.app.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["s3:GetObject"]
      Resource = "${aws_s3_bucket.data.arn}/*"
    }]
  })
}

# EC2 can't use a role directly. It uses an "instance profile", a thin wrapper around a role.
resource "aws_iam_instance_profile" "app" {
  name_prefix = "tf-learning-app-"
  role        = aws_iam_role.app.name
}

# ---------- EC2 ----------

resource "aws_instance" "app" {
  ami                    = data.aws_ssm_parameter.ami.value
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.app.id]
  iam_instance_profile   = aws_iam_instance_profile.app.name

  tags = merge(local.tags, { Name = "tf-learning-app" })
}
