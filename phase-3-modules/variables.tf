variable "region" {
  type    = string
  default = "eu-west-2"
}

variable "profile" {
  type        = string
  description = "AWS CLI profile. null = default credential chain"
  default     = null
}

# One entry per environment. The KEY (dev, staging) becomes each.key and the instance's identity in state;
# the VALUE holds that environment's settings.
variable "environments" {
  type = map(object({
    instance_type = string
  }))
  description = "Environments to create, keyed by name"
  default = {
    dev     = { instance_type = "t3.micro" }
    staging = { instance_type = "t3.micro" }
  }
}
