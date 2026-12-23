terraform {
  # Which Terraform CLI versions may run this config. "~> 1.10" = >= 1.10.0 and < 2.0.0
  # (the rightmost number may increase; the one before it is the ceiling).
  required_version = "~> 1.10"

  required_providers {
    local = {
      source  = "hashicorp/local" # registry address: namespace/type (registry.terraform.io implied)
      version = "~> 2.5"          # >= 2.5.0 and < 3.0.0, so minor/patch updates OK, major blocked
    }
  }
}
