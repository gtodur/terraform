# A module's outputs.tf is its OUTPUT contract. Anything not output here is invisible to the caller.

output "vpc_id" {
  value = data.aws_vpc.default.id
}

output "security_group_id" {
  value = aws_security_group.app.id
}
