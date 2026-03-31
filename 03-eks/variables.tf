# -------------------------------------------------------
# 03-eks/variables.tf
# Day 15 of the 30-Day Terraform Challenge
# -------------------------------------------------------

variable "aws_region" {
  description = "AWS region for the EKS cluster"
  type        = string
  default     = "us-east-1"
}

variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
  default     = "terraform-challenge-cluster"
}

variable "cluster_version" {
  description = "Kubernetes version for the EKS cluster"
  type        = string
  default     = "1.29"
}

variable "node_instance_type" {
  description = "EC2 instance type for the EKS worker nodes"
  type        = string
  default     = "t3.small"
}

variable "node_min_size" {
  description = "Minimum number of worker nodes"
  type        = number
  default     = 1
}

variable "node_max_size" {
  description = "Maximum number of worker nodes"
  type        = number
  default     = 3
}

variable "node_desired_size" {
  description = "Desired number of worker nodes"
  type        = number
  default     = 2
}

variable "nginx_replicas" {
  description = "Number of nginx pod replicas to deploy"
  type        = number
  default     = 2
}

variable "project_name" {
  type    = string
  default = "30-Day Terraform Challenge"
}

variable "owner" {
  type    = string
  default = "Belinda Ntinyari"
}
