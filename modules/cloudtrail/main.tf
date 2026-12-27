# One trail for the whole organization, applied in the management account: who did what, in every account and region.
# Management events only. The first copy of those is free; data events (every S3 read, every Lambda call) are billed
# per event, so they stay off.

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}
data "aws_organizations_organization" "this" {}

locals {
  account = data.aws_caller_identity.current.account_id
  bucket  = "${local.account}-${var.name}"
  # Built by hand: the bucket policy names the trail, and the trail needs the bucket first.
  trail_arn = "arn:aws:cloudtrail:${data.aws_region.current.region}:${local.account}:trail/${var.name}"
}

resource "aws_organizations_aws_service_access" "cloudtrail" {
  service_principal = "cloudtrail.amazonaws.com"
}

module "bucket" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.18.0"

  bucket                                = local.bucket
  versioning                            = { enabled = true } # an overwritten or deleted log can be brought back
  attach_deny_insecure_transport_policy = true
  attach_policy                         = true
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "CloudTrailChecksAcl"
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = "s3:GetBucketAcl"
        Resource  = "arn:aws:s3:::${local.bucket}"
        Condition = { StringEquals = { "aws:SourceArn" = local.trail_arn } }
      },
      {
        Sid       = "CloudTrailWrites"
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = "s3:PutObject"
        Resource  = [for id in [local.account, data.aws_organizations_organization.this.id] : "arn:aws:s3:::${local.bucket}/AWSLogs/${id}/*"]
        Condition = { StringEquals = { "aws:SourceArn" = local.trail_arn, "s3:x-amz-acl" = "bucket-owner-full-control" } }
      },
    ]
  })

  lifecycle_rule = [{
    id                            = "expire"
    enabled                       = true
    filter                        = {}
    expiration                    = { days = var.retention_days }
    noncurrent_version_expiration = { noncurrent_days = 30 }
  }]
}

resource "aws_cloudtrail" "this" {
  name                       = var.name
  s3_bucket_name             = module.bucket.s3_bucket_id
  is_organization_trail      = true
  is_multi_region_trail      = true
  enable_log_file_validation = true # signed digests: a changed or missing log shows

  depends_on = [aws_organizations_aws_service_access.cloudtrail, module.bucket] # the bucket policy, not just the bucket
}
