# OUTPUTS: values printed after apply and readable with `terraform output`.
# This is how a root module (or later, a child module) exposes results.

output "file_path" {
  description = "Where the greeting file was written"
  value       = local_file.greeting.filename
}

output "content" {
  description = "What was written to the file"
  value       = local_file.greeting.content
}

output "release_version" {
  description = "Version label held by terraform_data.release"
  value       = terraform_data.release.output.version
}

# Outputs that derive from a sensitive value MUST be marked sensitive, or Terraform refuses to plan.
# sensitive = true hides it in `plan`/`apply`/`output` listings. It does NOT encrypt it in state.
output "demo_secret" {
  description = "Echo of the fake secret, to practise sensitive outputs"
  value       = var.demo_secret
  sensitive   = true
}
