variable "name_prefix" {
  type        = string
  description = "Prefix for resource names"
}

variable "security_group_id" {
  type        = string
  description = "Security group to attach to the instance (comes from the network module)"
}

variable "bucket_arn" {
  type        = string
  description = "ARN of the bucket the instance role may read"
}

variable "ami_ssm_parameter" {
  type        = string
  description = "Public SSM parameter that points at the AMI to use"
  default     = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

variable "instance_type" {
  type        = string
  description = "EC2 instance size"
  default     = "t3.micro"
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to everything in this module"
  default     = {}
}
