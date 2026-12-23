variable "region" {
  type    = string
  default = "eu-west-2"
}

variable "profile" {
  type        = string
  description = "AWS CLI profile. null = default credential chain"
  default     = null
}

variable "cluster_name" {
  type    = string
  default = "tf-learning"
}

variable "kubernetes_version" {
  type        = string
  description = "Kubernetes minor version, e.g. \"1.34\". null = the EKS default. Check supported versions in the EKS docs"
  default     = null
}

variable "api_allowed_cidrs" {
  type        = list(string)
  description = "Who may reach the public Kubernetes API endpoint, as CIDRs. No default on purpose: pass your own IP, e.g. [\"203.0.113.7/32\"]"
}

variable "node_instance_type" {
  type    = string
  default = "t3.medium"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "app_namespace" {
  type        = string
  description = "Kubernetes namespace of the service account allowed to assume the IRSA role"
  default     = "default"
}

variable "app_service_account" {
  type        = string
  description = "Name of the Kubernetes service account allowed to assume the IRSA role"
  default     = "order-service"
}

variable "ci_deploy_role_arn" {
  type        = string
  description = "ARN of the IAM role the CI pipeline assumes to deploy (apply_role_arn from phase-5-oidc). null = no CI access"
  default     = null
}
