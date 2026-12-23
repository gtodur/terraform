provider "aws" {
  region  = var.region
  profile = var.profile
}

# A PUBLIC REGISTRY module: `source` is <namespace>/<name>/<provider> and `version` is a constraint.
# (Local-path modules have no `version`; registry modules should always have one.)
# Read the module's inputs/outputs on its registry page before using it.
module "data_bucket" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "~> 5.17" # >= 5.17.0 and < 6.0.0: takes bug fixes and features, blocks a breaking v6

  bucket_prefix = "tf-community-"
  force_destroy = true # lets `terraform destroy` delete a non-empty bucket

  versioning = {
    enabled = true
  }

  tags = {
    Project = "terraform-learning"
    Owner   = "guru"
  }
}
