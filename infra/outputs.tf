output "cluster_id" {
  description = "EKS cluster ID"
  value       = module.eks.cluster_id
}

output "cluster_endpoint" {
  description = "EKS cluster endpoint"
  value       = module.eks.cluster_endpoint
}

output "cluster_name" {
  description = "EKS cluster name"
  value       = module.eks.cluster_name
}

output "cluster_security_group_id" {
  description = "Security group ID attached to the EKS cluster"
  value       = module.eks.cluster_security_group_id
}

output "cluster_certificate_authority_data" {
  description = "Base64 encoded certificate data"
  value       = module.eks.cluster_certificate_authority_data
  sensitive   = true
}

output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = module.vpc.private_subnets
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.vpc.public_subnets
}

output "rds_endpoint" {
  description = "RDS endpoint"
  value       = var.enable_rds ? aws_db_instance.postgres[0].endpoint : null
}

output "rds_database_name" {
  description = "RDS database name"
  value       = var.enable_rds ? aws_db_instance.postgres[0].db_name : null
}

output "configure_kubectl" {
  description = "Command to configure kubectl"
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${module.eks.cluster_name}"
}

output "secrets_manager_secret_name" {
  description = "AWS Secrets Manager secret name for RDS credentials"
  value       = var.enable_rds ? aws_secretsmanager_secret.rds_password[0].name : null
}

output "secrets_manager_secret_arn" {
  description = "AWS Secrets Manager secret ARN for RDS credentials"
  value       = var.enable_rds ? aws_secretsmanager_secret.rds_password[0].arn : null
}

output "irsa_role_arn" {
  description = "IAM role ARN for service account (IRSA) to access Secrets Manager"
  value       = var.enable_rds ? module.irsa_secrets_manager[0].iam_role_arn : null
}

output "k8s_namespace" {
  description = "Kubernetes namespace for the application"
  value       = var.enable_rds ? kubernetes_namespace.app[0].metadata[0].name : null
}

output "k8s_service_account_name" {
  description = "Kubernetes service account name to use for IRSA"
  value       = "hello-devops"
}

# Karpenter outputs
output "karpenter_iam_role_arn" {
  description = "Karpenter controller IAM role ARN"
  value       = module.karpenter.iam_role_arn
}

output "karpenter_node_iam_role_name" {
  description = "IAM role name for Karpenter-provisioned nodes"
  value       = module.karpenter.node_iam_role_name
}

output "karpenter_node_iam_role_arn" {
  description = "IAM role ARN for Karpenter-provisioned nodes"
  value       = module.karpenter.node_iam_role_arn
}
