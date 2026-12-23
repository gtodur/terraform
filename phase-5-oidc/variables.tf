variable "region" {
  type    = string
  default = "eu-west-2"
}

variable "profile" {
  type        = string
  description = "AWS CLI profile used by YOU to create this bootstrap stack. null = default credential chain"
  default     = null
}

variable "github_repo" {
  type        = string
  description = "GitHub repository allowed to assume the roles, as owner/name"
  default     = "gtodur/concepts-playground"
}

variable "github_environment" {
  type        = string
  description = "GitHub environment whose approved jobs may assume the apply role"
  default     = "production"
}

variable "state_bucket" {
  type        = string
  description = "Name of the S3 bucket that holds Terraform state (from Phase 2). The plan role needs it to read state and take the lock"
}

variable "apply_policy_arn" {
  type        = string
  description = "Managed policy for the APPLY role. PowerUserAccess is a LEARNING default: it cannot manage IAM, so configs that create roles need more. Scope down for real use"
  default     = "arn:aws:iam::aws:policy/PowerUserAccess"
}
