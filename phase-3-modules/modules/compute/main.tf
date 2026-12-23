data "aws_ssm_parameter" "ami" {
  name = var.ami_ssm_parameter
}

resource "aws_iam_role" "app" {
  name_prefix = "${var.name_prefix}-app-"
  tags        = var.tags

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "read_bucket" {
  name = "read-data-bucket"
  role = aws_iam_role.app.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["s3:GetObject"]
      Resource = "${var.bucket_arn}/*"
    }]
  })
}

# ---------- Service-level resources the app uses ----------

# SQS queue: the app (e.g. order-service) puts/takes messages here. name_prefix avoids name clashes between envs.
resource "aws_sqs_queue" "orders" {
  name_prefix = "${var.name_prefix}-orders-"
  tags        = var.tags
}

# Secrets Manager secret: only the CONTAINER is created by Terraform. The value is set outside Terraform
# (see the experiment) so it never appears in code or state.
# recovery_window_in_days = 0 deletes immediately on destroy; the default keeps it 30 days, which would
# block re-creating a secret with the same name and keep costing money after a learning session.
resource "aws_secretsmanager_secret" "db_password" {
  name_prefix             = "${var.name_prefix}-db-password-"
  recovery_window_in_days = 0
  tags                    = var.tags
}

# Let the instance role use exactly these two things (kept as a separate policy from the bucket one).
resource "aws_iam_role_policy" "app_services" {
  name = "use-queue-and-secret"
  role = aws_iam_role.app.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["sqs:SendMessage", "sqs:ReceiveMessage", "sqs:DeleteMessage"]
        Resource = aws_sqs_queue.orders.arn
      },
      {
        Effect   = "Allow"
        Action   = ["secretsmanager:GetSecretValue"]
        Resource = aws_secretsmanager_secret.db_password.arn
      }
    ]
  })
}

resource "aws_iam_instance_profile" "app" {
  name_prefix = "${var.name_prefix}-app-"
  role        = aws_iam_role.app.name
}

resource "aws_instance" "app" {
  ami                    = data.aws_ssm_parameter.ami.value
  instance_type          = var.instance_type
  vpc_security_group_ids = [var.security_group_id]
  iam_instance_profile   = aws_iam_instance_profile.app.name

  # EXPLICIT dependency. Nothing in this block references aws_iam_role_policy.read_bucket, so Terraform
  # can't see that the instance needs it. IAM changes take a moment to propagate: without this the
  # instance could boot (and the app call S3) before the permission exists.
  depends_on = [aws_iam_role_policy.read_bucket, aws_iam_role_policy.app_services]

  tags = merge(var.tags, { Name = "${var.name_prefix}-app" })
}
