# A module's variables.tf is its INPUT contract: the only way the caller can configure it.

variable "name_prefix" {
  type        = string
  description = "Prefix for resource names, so several copies of the module don't clash"
}

variable "app_port" {
  type        = number
  description = "Port the app listens on; allowed in from inside the VPC only"
  default     = 8080
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to everything in this module"
  default     = {}
}
