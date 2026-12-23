# for expressions turn the per-environment instances into one map: { dev = ..., staging = ... }
output "bucket_names" {
  value = { for env, b in aws_s3_bucket.data : env => b.bucket }
}

output "instance_ids" {
  value = { for env, c in module.compute : env => c.instance_id }
}

output "security_group_ids" {
  value = { for env, n in module.network : env => n.security_group_id }
}

output "queue_urls" {
  value = { for env, c in module.compute : env => c.queue_url }
}

output "secret_arns" {
  value = { for env, c in module.compute : env => c.secret_arn }
}
