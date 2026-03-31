# -------------------------------------------------------
# 03-eks/outputs.tf
# -------------------------------------------------------

output "cluster_name" {
  description = "EKS cluster name"
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "EKS cluster API endpoint"
  value       = module.eks.cluster_endpoint
}

output "cluster_version" {
  description = "Kubernetes version running on the cluster"
  value       = module.eks.cluster_version
}

output "kubeconfig_command" {
  description = "Run this to configure kubectl for this cluster"
  value       = "aws eks update-kubeconfig --name ${module.eks.cluster_name} --region ${var.aws_region}"
}

output "verify_nodes_command" {
  description = "Run this after configuring kubectl to verify nodes are ready"
  value       = "kubectl get nodes"
}

output "verify_pods_command" {
  description = "Run this to confirm nginx pods are running"
  value       = "kubectl get pods -n default"
}

output "nginx_service_url" {
  description = "Run this to get the LoadBalancer URL for nginx (takes 2-3 min to provision)"
  value       = "kubectl get svc nginx-service -n default"
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "cost_warning" {
  description = "Reminder to destroy the cluster"
  value       = "REMEMBER: Run terraform destroy when done. EKS costs ~$0.14/hour."
}
