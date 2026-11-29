output "url" {
  description = "https URL of the site (CloudFront default domain)."
  value       = "https://${module.cdn.cloudfront_distribution_domain_name}"
}

output "bucket_name" {
  description = "Bucket to upload the build into."
  value       = module.bucket.s3_bucket_id
}

output "distribution_id" {
  description = "CloudFront distribution id, for cache invalidations."
  value       = module.cdn.cloudfront_distribution_id
}
