output "cluster_name" {
  value = module.eks.cluster_name
}

output "cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "oidc_provider_arn" {
  description = "Used for IRSA in item 4"
  value       = module.eks.oidc_provider_arn
}

output "cluster_iam_role_arn" {
  description = "Role the EKS control plane assumes"
  value       = module.eks.cluster_iam_role_arn
}

output "node_iam_role_arn" {
  description = "Role the worker nodes assume"
  value       = module.eks.node_iam_role_arn
}

output "update_kubeconfig_command" {
  value = "aws eks update-kubeconfig --region ${var.region} --name ${module.eks.cluster_name}${var.profile == null ? "" : " --profile ${var.profile}"}"
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "private_subnet_ids" {
  value = module.vpc.private_subnets
}

output "public_subnet_ids" {
  value = module.vpc.public_subnets
}

output "nat_public_ips" {
  description = "The address all private-subnet traffic leaves from"
  value       = module.vpc.nat_public_ips
}

output "db_endpoint" {
  description = "Host name the app connects to (resolves to a private IP)"
  value       = aws_db_instance.orders.address
}

output "db_secret_arn" {
  description = "Secrets Manager secret that holds the generated master password"
  value       = aws_db_instance.orders.master_user_secret[0].secret_arn
}

output "order_service_role_arn" {
  description = "Put this in the ServiceAccount annotation eks.amazonaws.com/role-arn"
  value       = aws_iam_role.order_service.arn
}
