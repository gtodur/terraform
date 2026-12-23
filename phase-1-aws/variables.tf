variable "region" {
  type        = string
  description = "AWS region to create everything in"
  default     = "ap-south-1"
}

variable "profile" {
  type        = string
  description = "AWS CLI profile to use. null = the default credential chain. Pass your sandbox profile with -var profile=<name>"
  default     = "k8s-tf"
}

variable "ami_ssm_parameter" {
  type        = string
  description = "Public SSM parameter that always points at the latest Amazon Linux 2023 AMI. Changing it changes the AMI, which forces the EC2 instance to be replaced."
  default     = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

variable "instance_type" {
  type        = string
  description = "EC2 instance size"
  default     = "t3.micro"
}
