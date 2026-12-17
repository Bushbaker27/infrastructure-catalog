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

  origin = merge(
    {
      s3 = {
        domain_name               = module.bucket.s3_bucket_bucket_regional_domain_name
        origin_access_control_key = "s3"
      }
    },
    local.api ? {
      api = {
        domain_name          = trimprefix(var.api_endpoint, "https://")
        custom_origin_config = { http_port = 80, https_port = 443, origin_protocol_policy = "https-only" }
      }
    } : {},
    local.media ? {
      media = {
        domain_name               = var.media.bucket_regional_domain_name
        origin_access_control_key = "s3"
      }
    } : {},
  )

  logging_config = var.log_bucket == null ? null : { bucket = var.log_bucket, prefix = "cloudfront/", include_cookies = false }

  cloudfront_functions = merge(
    var.spa_fallback ? { "${var.name}-spa" = { comment = "SPA fallback to /index.html", code = file("${path.module}/functions/spa.js") } } : {},
    local.api ? { "${var.name}-api" = { comment = "Strip the /api prefix", code = file("${path.module}/functions/api.js") } } : {},
  )

  default_cache_behavior = {
    target_origin_id           = "s3"
    viewer_protocol_policy     = "redirect-to-https"
    allowed_methods            = ["GET", "HEAD"]
    cached_methods             = ["GET", "HEAD"]
    cache_policy_id            = "658327ea-f89d-4fab-a63d-7e88639e58f6" # AWS managed "CachingOptimized"
    response_headers_policy_id = local.security_headers
    function_association       = var.spa_fallback ? { viewer-request = { function_key = "${var.name}-spa" } } : null
  }

  # Same-origin API: no CORS, no preflights, no separate api.<domain> certificate or records.
  ordered_cache_behavior = concat(local.api ? [{
    path_pattern               = "/api/*"
    target_origin_id           = "api"
    viewer_protocol_policy     = "https-only"
    allowed_methods            = ["GET", "HEAD", "OPTIONS", "PUT", "POST", "PATCH", "DELETE"]
    cached_methods             = ["GET", "HEAD"]
    cache_policy_id            = "4135ea2d-6df8-44a3-9df3-4b5a84be39ad" # AWS managed "CachingDisabled"
    origin_request_policy_id   = "b689b0a8-53d0-40ab-baf2-68738e2966ac" # AWS managed "AllViewerExceptHostHeader": forwards Authorization
    response_headers_policy_id = local.security_headers
    function_association       = { viewer-request = { function_key = "${var.name}-api" } }
    }] : [],
    # Private media: CloudFront checks the signed cookies before serving, from cache or the bucket.
    [for p in try(var.media.path_patterns, []) : {
      path_pattern               = p
      target_origin_id           = "media"
      viewer_protocol_policy     = "https-only"
      allowed_methods            = ["GET", "HEAD"]
      cached_methods             = ["GET", "HEAD"]
      cache_policy_id            = "658327ea-f89d-4fab-a63d-7e88639e58f6" # AWS managed "CachingOptimized"
      response_headers_policy_id = local.security_headers
      trusted_key_groups         = [aws_cloudfront_key_group.media[0].id]
    }],
  )

  aliases = local.custom ? [var.domain.name] : null
  viewer_certificate = local.custom ? {
    acm_certificate_arn = module.certificate.acm_certificate_arn
    ssl_support_method  = "sni-only"
    } : {
    cloudfront_default_certificate = true
  }
}

# Optional custom domain: us-east-1 certificate (CloudFront requirement) and A/AAAA aliases in a zone in this account.
locals {
  custom           = var.domain != null
  api              = var.api_endpoint != null
  media            = var.media != null
  security_headers = "67f7725c-6f97-4210-82d7-5512b31e9d03" # AWS managed "SecurityHeadersPolicy": HSTS, nosniff, frame DENY, referrer
}

data "aws_route53_zone" "this" {
  count = local.custom ? 1 : 0
  name  = coalesce(var.domain.zone_name, var.domain.name) # default: the site sits at its own zone's apex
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

# Signed-cookie key for media. The app signs with the private key from SSM; CloudFront checks with the public key.
# shortcut: the private key is also in Terraform state (encrypted, private bucket); replace tls_private_key.media to
# rotate it if the state is ever exposed.
resource "tls_private_key" "media" {
  count     = local.media ? 1 : 0
  algorithm = "RSA"
  rsa_bits  = 2048 # CloudFront accepts RSA 2048 for signing keys
}

resource "aws_cloudfront_public_key" "media" {
  count       = local.media ? 1 : 0
  name_prefix = "${var.name}-media-"
  encoded_key = tls_private_key.media[0].public_key_pem
  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_cloudfront_key_group" "media" {
  count = local.media ? 1 : 0
  name  = "${var.name}-media"
  items = [aws_cloudfront_public_key.media[0].id]
}

resource "aws_ssm_parameter" "media_key" {
  count = local.media ? 1 : 0
  name  = "/${var.name}/media-signing-key"
  type  = "SecureString" # AWS managed aws/ssm key: readers need only ssm:GetParameter
  value = jsonencode({ keyPairId = aws_cloudfront_public_key.media[0].id, privateKey = tls_private_key.media[0].private_key_pem })
}
