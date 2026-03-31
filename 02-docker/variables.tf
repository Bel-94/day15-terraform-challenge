# -------------------------------------------------------
# 02-docker/variables.tf
# -------------------------------------------------------

variable "nginx_image" {
  description = "Docker image to use for the nginx container"
  type        = string
  default     = "nginx:latest"
}

variable "container_name" {
  description = "Name of the Docker container"
  type        = string
  default     = "terraform-nginx-day15"
}

variable "host_port" {
  description = "Host port to expose the container on"
  type        = number
  default     = 8080
}

variable "nginx_host" {
  description = "NGINX_HOST environment variable value"
  type        = string
  default     = "localhost"
}
