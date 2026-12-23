output "bucket_name" {
  value = module.data_bucket.s3_bucket_id
}

output "bucket_arn" {
  value = module.data_bucket.s3_bucket_arn
}
