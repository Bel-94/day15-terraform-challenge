# -------------------------------------------------------
# 02-docker/outputs.tf
# -------------------------------------------------------

output "container_name" {
  description = "Name of the running container"
  value       = docker_container.nginx.name
}

output "container_id" {
  description = "Docker container ID"
  value       = docker_container.nginx.id
}

output "access_url" {
  description = "URL to access the nginx container"
  value       = "http://localhost:${var.host_port}"
}

output "test_command" {
  description = "Run this command to verify the container is responding"
  value       = "curl -s http://localhost:${var.host_port} | head -5"
}

output "docker_ps_command" {
  description = "Run this to confirm the container is running"
  value       = "docker ps --filter name=${var.container_name}"
}
