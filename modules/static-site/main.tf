# Composes two community modules because the bucket policy needs the distribution ARN and the distribution needs
# the bucket: a cycle between two units, but fine inside one module.

module "bucket" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.18.0"

  bucket                                = var.name
  force_destroy                         = true # holds only build output, which is reproducible
  attach_deny_insecure_transport_policy = true
  attach_policy                         = true
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "CloudFrontRead"
      Effect    = "Allow"
      Principal = { Service = "cloudfront.amazonaws.com" }
      Action    = "s3:GetObject"
      Resource  = "arn:aws:s3:::${var.name}/*"
      Condition = { StringEquals = { "AWS:SourceArn" = module.cdn.cloudfront_distribution_arn } }
    }]
  })
}

module "cdn" {
  source  = "terraform-aws-modules/cloudfront/aws"
  version = "6.8.0"

  comment             = var.name
  default_root_object = "index.html"
  price_class         = var.price_class
  http_version        = "http2and3"

  origin_access_control = {
    s3 = {
      name             = var.name
      origin_type      = "s3"
      signing_behavior = "always"
      signing_protocol = "sigv4"
    }
  }

  origin = {
    s3 = {
      domain_name               = module.bucket.s3_bucket_bucket_regional_domain_name
      origin_access_control_key = "s3"
    }
  }

  default_cache_behavior = {
    target_origin_id           = "s3"
    viewer_protocol_policy     = "redirect-to-https"
    allowed_methods            = ["GET", "HEAD"]
    cached_methods             = ["GET", "HEAD"]
    cache_policy_id            = "658327ea-f89d-4fab-a63d-7e88639e58f6" # AWS managed "CachingOptimized"
    response_headers_policy_id = "67f7725c-6f97-4210-82d7-5512b31e9d03" # AWS managed "SecurityHeadersPolicy": HSTS, nosniff, frame DENY, referrer
  }

  aliases = local.custom ? [var.domain.name] : null
  viewer_certificate = local.custom ? {
    acm_certificate_arn = module.certificate.acm_certificate_arn
    ssl_support_method  = "sni-only"
    } : {
    cloudfront_default_certificate = true
  }

  # Client-side routes (/transfers, /auth/callback) have no object in the bucket; serve the app instead.
  custom_error_response = var.spa_fallback ? [
    for code in [403, 404] : { error_code = code, response_code = 200, response_page_path = "/index.html", error_caching_min_ttl = 0 }
  ] : null
}

# Optional custom domain: us-east-1 certificate (CloudFront requirement) and A/AAAA aliases in a zone in this account.
locals {
  custom = var.domain != null
}

data "aws_route53_zone" "this" {
  count = local.custom ? 1 : 0
  name  = var.domain.zone_name
}

module "certificate" {
  source  = "terraform-aws-modules/acm/aws"
  version = "6.3.1"

  create_certificate = local.custom
  region             = "us-east-1"
  domain_name        = try(var.domain.name, "")
  zone_id            = try(data.aws_route53_zone.this[0].zone_id, "")
  validation_method  = "DNS"
}

resource "aws_route53_record" "site" {
  for_each = local.custom ? toset(["A", "AAAA"]) : toset([])
  zone_id  = data.aws_route53_zone.this[0].zone_id
  name     = var.domain.name
  type     = each.value
  alias {
    name                   = module.cdn.cloudfront_distribution_domain_name
    zone_id                = module.cdn.cloudfront_distribution_hosted_zone_id
    evaluate_target_health = false
  }
}
