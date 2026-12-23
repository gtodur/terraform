output "instance_id" {
  value = aws_instance.app.id
}

output "role_arn" {
  value = aws_iam_role.app.arn
}

output "queue_url" {
  value = aws_sqs_queue.orders.url
}

output "secret_arn" {
  value = aws_secretsmanager_secret.db_password.arn
}
