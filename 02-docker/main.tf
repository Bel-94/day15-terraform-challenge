# -------------------------------------------------------
# 02-docker/main.tf
# Day 15 of the 30-Day Terraform Challenge
#
# Uses the Docker provider (kreuzwerker/docker) to manage
# containers locally. This is an excellent way to test
# containerised app configurations before deploying to
# EKS or ECS — no AWS account needed, runs on your laptop.
#
# PREREQUISITE: Docker must be running locally.
# Windows/Mac: Docker Desktop must be open.
# Linux: sudo systemctl start docker
#
# After apply: nginx will be available at localhost:8080
# -------------------------------------------------------

terraform {
  required_version = ">= 1.0.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

# -------------------------------------------------------
# Docker provider — connects to local Docker daemon
# No configuration needed for local Docker Desktop
# -------------------------------------------------------
provider "docker" {}

# -------------------------------------------------------
# Docker Image
# Pulls nginx:latest from Docker Hub.
# keep_locally = false means the image is removed when
# you run terraform destroy (saves disk space).
# keep_locally = true would keep it cached locally.
# -------------------------------------------------------
resource "docker_image" "nginx" {
  name         = var.nginx_image
  keep_locally = false
  platform     = "linux/amd64"
}

# -------------------------------------------------------
# Docker Container
# Creates and starts the nginx container.
# ports block maps container port 80 → host port 8080
# so you can access it at http://localhost:8080
# -------------------------------------------------------
resource "docker_container" "nginx" {
  image = docker_image.nginx.image_id
  name  = var.container_name

  # Restart policy — "unless-stopped" keeps the container
  # running across Docker restarts but allows terraform
  # destroy to stop it cleanly
  restart = "unless-stopped"

  ports {
    internal = 80
    external = var.host_port
  }

  # Environment variables passed to the container
  env = [
    "NGINX_HOST=${var.nginx_host}",
    "ENVIRONMENT=dev",
    "MANAGED_BY=Terraform"
  ]

  labels {
    label = "managed_by"
    value = "terraform"
  }

  labels {
    label = "day"
    value = "day-15"
  }

  labels {
    label = "project"
    value = "30-day-terraform-challenge"
  }
}
