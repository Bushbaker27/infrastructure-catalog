output "bucket_name" {
  description = "Bucket holding the logs, under AWSLogs/<organization id>/<account id>/CloudTrail/."
  value       = module.bucket.s3_bucket_id
}
