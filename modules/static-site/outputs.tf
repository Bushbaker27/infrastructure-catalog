output "url" {
  description = "https URL of the site (custom domain if set, else the CloudFront domain)."
  value       = "https://${local.custom ? var.domain.name : module.cdn.cloudfront_distribution_domain_name}"
}

output "bucket_name" {
  description = "Bucket to upload the build into."
  value       = module.bucket.s3_bucket_id
}

output "distribution_id" {
  description = "CloudFront distribution id, for cache invalidations."
  value       = module.cdn.cloudfront_distribution_id
}

output "media_key_parameter" {
  description = "SSM SecureString holding the media signing key: JSON { keyPairId, privateKey } (PKCS#1 PEM). Null without media."
  value       = try(aws_ssm_parameter.media_key[0].name, null)
}
