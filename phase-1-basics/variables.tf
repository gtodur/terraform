# INPUTS: values the caller can set. Each has a type, an optional default, and a description.
# Without a default, Terraform prompts for the value (or fails in CI).

variable "env" {
  type        = string
  description = "Environment name, used in the generated file name"
  default     = "dev"
}

variable "name" {
  type        = string
  description = "Who the greeting is for"
  default     = "Guru"
}

variable "app_version" {
  type        = string
  description = "Version label. Stands in for a resource tag (updatable in place)"
  default     = "1.0.0"
}

variable "demo_secret" {
  type        = string
  description = "Fake secret to see what ends up in state. Marked sensitive: hidden in plan/output, NOT hidden in the state file"
  default     = "not-a-real-secret-123"
  sensitive   = true
}
