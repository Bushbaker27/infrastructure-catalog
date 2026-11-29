output "url" {
  description = "https URL of the site (CloudFront default domain)."
  value       = "https://${aws_cloudfront_distribution.this.domain_name}"
}

output "bucket_name" {
  description = "Bucket to upload the build into."
  value       = aws_s3_bucket.this.id
}

output "distribution_id" {
  description = "CloudFront distribution id, for cache invalidations."
  value       = aws_cloudfront_distribution.this.id
}
