# Deploys:
# 1. A VPC (network)
# 2. An EKS cluster 
# 3. An nginx Deployment on the cluster using the Kubernetes provider

# DESTROY IMMEDIATELY after confirming it works.

# TIME WARNING: provisioning takes 10–15 minutes.

terraform {
  required_version = ">= 1.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.0"
    }
  }

  backend "s3" {
    bucket       = "belinda-terraform-state-30daychallenge"
    key          = "day15/eks/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
    encrypt      = true
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project   = var.project_name
      Owner     = var.owner
      ManagedBy = "Terraform"
      Day       = "Day 15"
    }
  }
}

# -------------------------------------------------------
# Kubernetes Provider  Connects to the EKS cluster AFTER it is created.

provider "kubernetes" {
  host                   = module.eks.cluster_endpoint
  cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)

  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args = [
      "eks",
      "get-token",
      "--cluster-name",
      module.eks.cluster_name,
      "--region",
      var.aws_region
    ]
  }
}

# Data source — fetch available AZs in the region

data "aws_availability_zones" "available" {
  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

# VPC — the network the EKS cluster lives in

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.0"

  name = "${var.cluster_name}-vpc"
  cidr = "10.0.0.0/16"

  azs             = slice(data.aws_availability_zones.available.names, 0, 3)
  private_subnets = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  public_subnets  = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]

  # NAT Gateway lets private subnet nodes reach the internet to pull container images without being publicly reachable
  enable_nat_gateway   = true
  single_nat_gateway   = true
  enable_dns_hostnames = true

  # Required tags for EKS to discover subnets
  public_subnet_tags = {
    "kubernetes.io/role/elb" = 1
  }

  private_subnet_tags = {
    "kubernetes.io/role/internal-elb" = 1
  }
}

# EKS Cluster

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.0"

  cluster_name    = var.cluster_name
  cluster_version = var.cluster_version

  vpc_id                         = module.vpc.vpc_id
  subnet_ids                     = module.vpc.private_subnets
  cluster_endpoint_public_access = true

  # Managed Node Group. AWS manages the EC2 instances  they are automatically updated, replaced on failure, and drained before  termination. This is the recommended approach for
  # most production EKS workloads.
  
  eks_managed_node_groups = {
    default = {
      min_size       = var.node_min_size
      max_size       = var.node_max_size
      desired_size   = var.node_desired_size
      instance_types = [var.node_instance_type]

      # Use the latest Amazon Linux 2 EKS-optimised AMI
      ami_type = "AL2_x86_64"
    }
  }

  tags = {
    Environment = "dev"
    Challenge   = "30DayTerraform"
  }
}

# -------------------------------------------------------
# Kubernetes Deployment  nginx. This resource is created AFTER the EKS cluster exists.

resource "kubernetes_deployment" "nginx" {
  depends_on = [module.eks]

  metadata {
    name      = "nginx-deployment"
    namespace = "default"
    labels = {
      app        = "nginx"
      managed_by = "terraform"
      day        = "day-15"
    }
  }

  spec {
    replicas = var.nginx_replicas

    selector {
      match_labels = {
        app = "nginx"
      }
    }

    template {
      metadata {
        labels = {
          app = "nginx"
        }
      }

      spec {
        container {
          image = "nginx:latest"
          name  = "nginx"

          port {
            container_port = 80
          }

          resources {
            limits = {
              cpu    = "500m"
              memory = "128Mi"
            }
            requests = {
              cpu    = "250m"
              memory = "64Mi"
            }
          }
        }
      }
    }
  }
}

# Kubernetes Service, exposes nginx externally

resource "kubernetes_service" "nginx" {
  depends_on = [kubernetes_deployment.nginx]

  metadata {
    name      = "nginx-service"
    namespace = "default"
    labels = {
      app        = "nginx"
      managed_by = "terraform"
    }
  }

  spec {
    selector = {
      app = "nginx"
    }

    port {
      port        = 80
      target_port = 80
    }

    type = "LoadBalancer"
  }
}
