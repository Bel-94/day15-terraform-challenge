# Uses the Docker provider (kreuzwerker/docker) to manage containers locally.

terraform {
  required_version = ">= 1.0.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

# Docker provider — connects to local Docker daemon

provider "docker" {}

# Docker Image  Pulls nginx:latest from Docker Hub.

resource "docker_image" "nginx" {
  name         = var.nginx_image
  keep_locally = false
  platform     = "linux/amd64"
}

# Docker Container  Creates and starts the nginx container.

resource "docker_container" "nginx" {
  image = docker_image.nginx.image_id
  name  = var.container_name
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
