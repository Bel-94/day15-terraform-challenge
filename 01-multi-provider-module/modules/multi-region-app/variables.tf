# -------------------------------------------------------
# modules/multi-region-app/variables.tf
# -------------------------------------------------------

variable "app_name" {
  description = "Application name — used to name all resources"
  type        = string
}

variable "environment" {
  description = "Environment name — appended to bucket names for uniqueness"
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Project name tag"
  type        = string
  default     = "30-Day Terraform Challenge"
}

variable "owner" {
  description = "Owner tag"
  type        = string
  default     = "Belinda Ntinyari"
}
