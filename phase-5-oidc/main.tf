provider "aws" {
  region  = var.region
  profile = var.profile
}

# Run this stack ONCE from your own machine with your own credentials (the chicken-and-egg step: CI can't
# create the identity CI itself will use). After that, CI needs no stored keys at all.

# 1. TRUST GITHUB: register GitHub's OIDC issuer in this AWS account. There can only be ONE per account for
#    this URL; if it already exists you get EntityAlreadyExists, and should reference it with a data source instead.
resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"] # the "audience" the token must be minted for
}

# 2. PLAN ROLE: for pull requests. Read-only on the account, plus access to the state bucket.
resource "aws_iam_role" "plan" {
  name_prefix = "github-tf-plan-"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Federated = aws_iam_openid_connect_provider.github.arn }
      Action    = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          # A list means "any of these". Only (a) workflow runs triggered by a PULL REQUEST on this repo, and
          # (b) runs on the main branch (the apply workflow's read-only plan job). No other repo, no other branch.
          "token.actions.githubusercontent.com:sub" = [
            "repo:${var.github_repo}:pull_request",
            "repo:${var.github_repo}:ref:refs/heads/main",
          ]
        }
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "plan_readonly" {
  role       = aws_iam_role.plan.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

# Terraform reads the state object and, with use_lockfile, writes a small .tflock object even during a plan.
resource "aws_iam_role_policy" "plan_state" {
  name = "state-bucket-access"
  role = aws_iam_role.plan.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:ListBucket"]
        Resource = "arn:aws:s3:::${var.state_bucket}"
      },
      {
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
        Resource = "arn:aws:s3:::${var.state_bucket}/*"
      }
    ]
  })
}

# 3. APPLY ROLE: can change things, so it is only assumable by jobs running in the approved `production`
#    GitHub environment (which has a required reviewer). A PR can never assume it.
resource "aws_iam_role" "apply" {
  name_prefix = "github-tf-apply-"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Federated = aws_iam_openid_connect_provider.github.arn }
      Action    = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          "token.actions.githubusercontent.com:sub" = "repo:${var.github_repo}:environment:${var.github_environment}"
        }
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "apply" {
  role       = aws_iam_role.apply.name
  policy_arn = var.apply_policy_arn
}
