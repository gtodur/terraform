# IRSA (IAM Roles for Service Accounts): lets ONE Kubernetes ServiceAccount assume ONE IAM role, so a pod
# gets AWS permissions without access keys and without using the (broad) node role.
# Terraform side = the IAM role and its trust. Kubernetes side = a ServiceAccount annotated with the role ARN.

locals {
  # Which Kubernetes identity may assume the role: the ServiceAccount <namespace>/<name>.
  irsa_subject = "system:serviceaccount:${var.app_namespace}:${var.app_service_account}"
}

# TRUST POLICY: "a web identity token signed by THIS cluster's OIDC provider may assume this role,
# but only for this exact ServiceAccount, and only when the token is meant for AWS STS".
resource "aws_iam_role" "order_service" {
  name_prefix = "${var.cluster_name}-order-service-"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Federated = module.eks.oidc_provider_arn }
      Action    = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "${module.eks.oidc_provider}:sub" = local.irsa_subject
          "${module.eks.oidc_provider}:aud" = "sts.amazonaws.com"
        }
      }
    }]
  })
}

# PERMISSIONS: what the pod may do once it has the role. Just read the database secret from item 3.
resource "aws_iam_role_policy" "order_service_db_secret" {
  name = "read-db-secret"
  role = aws_iam_role.order_service.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["secretsmanager:GetSecretValue"]
      Resource = aws_db_instance.orders.master_user_secret[0].secret_arn
    }]
  })
}
