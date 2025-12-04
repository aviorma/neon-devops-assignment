################################################################################
# Password Generation
################################################################################

resource "random_password" "rds_password" {
  count = var.enable_rds ? 1 : 0

  length  = 32
  special = true
  # Avoid characters that might cause issues in connection strings
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

################################################################################
# AWS Secrets Manager
################################################################################

resource "aws_secretsmanager_secret" "rds_password" {
  count = var.enable_rds ? 1 : 0

  name        = "${var.cluster_name}-rds-password"
  description = "RDS PostgreSQL password for ${var.cluster_name}"

  # Recovery window: 30 days for production, immediate deletion for staging
  recovery_window_in_days = var.environment == "production" ? 30 : 0

  tags = {
    Name        = "${var.cluster_name}-rds-password"
    Environment = var.environment
  }
}

resource "aws_secretsmanager_secret_version" "rds_password" {
  count = var.enable_rds ? 1 : 0

  secret_id = aws_secretsmanager_secret.rds_password[0].id
  secret_string = jsonencode({
    username = var.rds_username
    password = random_password.rds_password[0].result
    engine   = "postgres"
    host     = aws_db_instance.postgres[0].address
    port     = aws_db_instance.postgres[0].port
    dbname   = var.rds_database_name
  })
}

################################################################################
# IAM Policy for Secrets Manager Access
################################################################################

resource "aws_iam_policy" "secrets_manager_read" {
  count = var.enable_rds ? 1 : 0

  name        = "${var.cluster_name}-secrets-manager-read"
  description = "Allow reading secrets from AWS Secrets Manager"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Resource = aws_secretsmanager_secret.rds_password[0].arn
      }
    ]
  })

  tags = {
    Name = "${var.cluster_name}-secrets-manager-read"
  }
}

################################################################################
# IRSA - IAM Role for Service Accounts
################################################################################

module "irsa_secrets_manager" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role-for-service-accounts-eks"
  version = "~> 5.0"

  count = var.enable_rds ? 1 : 0

  role_name = "${var.cluster_name}-app-secrets-access"

  role_policy_arns = {
    secrets_manager = aws_iam_policy.secrets_manager_read[0].arn
  }

  oidc_providers = {
    main = {
      provider_arn               = module.eks.oidc_provider_arn
      namespace_service_accounts = ["${var.k8s_namespace}:hello-devops"]
    }
  }

  tags = {
    Name = "${var.cluster_name}-app-secrets-access"
  }
}
