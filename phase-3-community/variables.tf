variable "region" {
  type    = string
  default = "eu-west-2"
}

variable "profile" {
  type        = string
  description = "AWS CLI profile. null = default credential chain"
  default     = null
}
