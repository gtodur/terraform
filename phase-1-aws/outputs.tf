output "bucket_name" {
  value = aws_s3_bucket.data.bucket
}

output "instance_id" {
  value = aws_instance.app.id
}

output "security_group_id" {
  value = aws_security_group.app.id
}

output "role_arn" {
  value = aws_iam_role.app.arn
}
