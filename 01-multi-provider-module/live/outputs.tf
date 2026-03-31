# -------------------------------------------------------
# live/outputs.tf
# -------------------------------------------------------

output "primary_bucket_id" {
  description = "Primary bucket (us-east-1)"
  value       = module.multi_region_app.primary_bucket_id
}

output "primary_bucket_arn" {
  value = module.multi_region_app.primary_bucket_arn
}

output "replica_bucket_id" {
  description = "Replica bucket (us-west-2)"
  value       = module.multi_region_app.replica_bucket_id
}

output "replica_bucket_arn" {
  value = module.multi_region_app.replica_bucket_arn
}

output "deployment_summary" {
  value = {
    primary_region = "us-east-1"
    replica_region = "us-west-2"
    primary_bucket = module.multi_region_app.primary_bucket_id
    replica_bucket = module.multi_region_app.replica_bucket_id
  }
}
