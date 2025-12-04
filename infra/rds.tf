################################################################################
# RDS PostgreSQL Database
################################################################################

resource "aws_db_subnet_group" "postgres" {
  count = var.enable_rds ? 1 : 0

  name       = "${var.cluster_name}-postgres-subnet"
  subnet_ids = module.vpc.private_subnets

  tags = {
    Name = "${var.cluster_name}-postgres-subnet"
  }
}

resource "aws_security_group" "rds" {
  count = var.enable_rds ? 1 : 0

  name        = "${var.cluster_name}-rds-sg"
  description = "Security group for RDS PostgreSQL"
  vpc_id      = module.vpc.vpc_id

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [module.eks.node_security_group_id]
    description     = "Allow PostgreSQL from EKS nodes"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound"
  }

  tags = {
    Name = "${var.cluster_name}-rds-sg"
  }
}

resource "aws_db_instance" "postgres" {
  count = var.enable_rds ? 1 : 0

  identifier     = "${var.cluster_name}-postgres"
  engine         = "postgres"
  engine_version = "15.4"

  # Instance configuration
  instance_class    = var.rds_instance_class
  allocated_storage = var.rds_allocated_storage
  storage_encrypted = true

  # Database configuration
  db_name  = var.rds_database_name
  username = var.rds_username
  password = random_password.rds_password[0].result

  # Network configuration
  db_subnet_group_name   = aws_db_subnet_group.postgres[0].name
  vpc_security_group_ids = [aws_security_group.rds[0].id]

  # Backup configuration
  backup_retention_period   = var.environment == "production" ? 7 : 1
  skip_final_snapshot       = var.environment != "production"
  final_snapshot_identifier = var.environment == "production" ? "${var.cluster_name}-postgres-final-${formatdate("YYYY-MM-DD-hhmm", timestamp())}" : null

  # High availability
  multi_az            = var.environment == "production"
  publicly_accessible = false

  # Protection
  deletion_protection   = var.environment == "production"
  copy_tags_to_snapshot = true

  # Storage autoscaling
  max_allocated_storage = var.rds_max_allocated_storage

  tags = {
    Name = "${var.cluster_name}-postgres"
  }
}
