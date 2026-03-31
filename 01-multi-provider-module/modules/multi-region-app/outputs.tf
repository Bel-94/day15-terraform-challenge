# -------------------------------------------------------
# modules/multi-region-app/outputs.tf
# -------------------------------------------------------

output "primary_bucket_id" {
  description = "ID of the primary region bucket"
  value       = aws_s3_bucket.primary.id
}

output "primary_bucket_arn" {
  description = "ARN of the primary region bucket"
  value       = aws_s3_bucket.primary.arn
}

output "replica_bucket_id" {
  description = "ID of the replica region bucket"
  value       = aws_s3_bucket.replica.id
}

output "replica_bucket_arn" {
  description = "ARN of the replica region bucket"
  value       = aws_s3_bucket.replica.arn
}
