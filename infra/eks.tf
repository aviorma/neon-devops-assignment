################################################################################
# EKS Cluster Configuration
################################################################################

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.0"

  cluster_name    = var.cluster_name
  cluster_version = var.kubernetes_version

  # Network configuration
  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  # Access configuration
  cluster_endpoint_public_access = true

  # IAM configuration
  enable_cluster_creator_admin_permissions = true

  # EKS Add-ons
  cluster_addons = {
    coredns = {
      most_recent = true
    }
    kube-proxy = {
      most_recent = true
    }
    vpc-cni = {
      most_recent = true
    }
    aws-ebs-csi-driver = {
      most_recent = true
    }
    aws-secrets-store-csi-driver-provider-aws = {
      most_recent = true
    }
  }

  # Managed node groups (bootstrap nodes)
  eks_managed_node_groups = {
    default = {
      name = "${var.cluster_name}-node-group"

      instance_types = var.node_instance_types
      capacity_type  = var.node_capacity_type

      min_size     = var.node_min_size
      max_size     = var.node_max_size
      desired_size = var.node_desired_size

      disk_size = 50

      labels = {
        Environment = var.environment
        NodeGroup   = "default"
      }

      tags = {
        Name = "${var.cluster_name}-node"
      }
    }
  }

  # Allow Karpenter to discover and manage nodes
  node_security_group_tags = {
    "karpenter.sh/discovery" = var.cluster_name
  }

  tags = {
    Name = var.cluster_name
  }
}

################################################################################
# Application Namespace
################################################################################

resource "kubernetes_namespace" "app" {
  count = var.enable_rds ? 1 : 0

  metadata {
    name = var.k8s_namespace

    labels = {
      environment = var.environment
      managed-by  = "terraform"
    }
  }

  depends_on = [module.eks]
}
