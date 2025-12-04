# Hello DevOps - EKS Assignment

Simple Hello World Go application deployed on AWS EKS with Infrastructure as Code.

## Project Structure

```
├── main.go                    # Go application
├── Dockerfile                 # Multi-stage Docker build
├── helm/hello-devops/         # Custom Helm chart
├── infra/                     # Terraform (VPC, EKS, RDS)
└── .github/workflows/         # CI/CD pipeline
```

## Quick Start

```bash
# 1. Build and run locally
go run main.go
curl http://localhost:8080/

# 2. Deploy infrastructure
cd infra
cp terraform.tfvars.example terraform.tfvars
terraform init && terraform apply

# 3. Configure kubectl
aws eks update-kubeconfig --region us-east-1 --name hello-devops-staging

# 4. Deploy application
helm upgrade --install hello-devops ./helm/hello-devops \
  --namespace hello-devops-staging \
  --values ./helm/values/values-staging.yaml
```

## Application

- **Language**: Go
- **Port**: 8080
- **Endpoints**:
  - `/` - Hello World
  - `/health/liveness` - Liveness check
  - `/health/readiness` - Readiness check (includes DB)
  - `/db` - Database status (bonus)

## Dockerfile

- Multi-stage build (golang:1.21-alpine → alpine:3.23)
- Non-root user (UID 1000)
- Non-privileged port (8080)
- Minimal image size

## Helm Chart

Custom chart with:
- Deployment with health probes
- Service (ClusterIP)
- HorizontalPodAutoscaler
- PodDisruptionBudget
- Ingress (optional)
- Environment-specific values (staging/production)

## Terraform Infrastructure

```
infra/
├── versions.tf      # Provider versions
├── providers.tf     # Provider configs
├── vpc.tf           # VPC, subnets, NAT
├── eks.tf           # EKS cluster, node groups
├── rds.tf           # PostgreSQL (bonus)
├── secrets.tf       # Secrets Manager, IRSA
├── karpenter.tf     # Node autoscaling
├── variables.tf     # Input variables
└── outputs.tf       # Outputs
```

**Resources created**:
- VPC with public/private subnets
- EKS cluster with managed node groups
- RDS PostgreSQL (bonus feature)

## CI/CD Pipeline

GitHub Actions workflow:
1. Run Go tests
2. Build Docker image
3. Push to Docker Hub
4. Deploy to EKS (staging/production)

**Required secrets**:
- `DOCKERHUB_TOKEN`
- `DOCKERHUB_USER` (variable)

## Bonus: Database Integration

- PostgreSQL via RDS
- Automated password generation
- AWS Secrets Manager storage
- CSI driver for secret injection

## Deployment

**Staging**:
```bash
helm upgrade --install hello-devops ./helm/hello-devops \
  --namespace hello-devops-staging \
  --values ./helm/values/values-staging.yaml
```

**Production**:
```bash
helm upgrade --install hello-devops ./helm/hello-devops \
  --namespace hello-devops-production \
  --values ./helm/values/values-production.yaml
```

## Cleanup

```bash
helm uninstall hello-devops -n hello-devops-staging
cd infra && terraform destroy
```
