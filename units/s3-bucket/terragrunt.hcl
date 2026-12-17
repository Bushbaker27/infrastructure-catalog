include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "tfr:///terraform-aws-modules/s3-bucket/aws?version=5.18.0"
}

# Optional: allow browser uploads from a static-site unit's URL.
dependency "site" {
  enabled      = try(values.cors_site_path, null) != null
  config_path  = try(values.cors_site_path, "../site")
  mock_outputs = { url = "https://mock.cloudfront.net" }
}

locals {
  versioning = try(values.versioning, true)
  has_cors   = try(values.cors_site_path, null) != null || length(try(values.extra_cors_origins, [])) > 0
}

inputs = merge({
  # Account id prefix keeps global bucket names unique.
  bucket                                = "${include.root.locals.account_id}-${values.name}"
  versioning                            = local.versioning ? { enabled = true } : {}
  attach_deny_insecure_transport_policy = true

  # Default is SSE-S3. sse_kms = true uses SSE-KMS with kms_key_arn, or the AWS managed aws/s3 key when unset.
  # Bucket keys cut KMS request charges by ~99%.
  server_side_encryption_configuration = try(values.sse_kms, false) ? {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm     = "aws:kms"
        kms_master_key_id = try(values.kms_key_arn, null)
      }
      bucket_key_enabled = true
    }
  } : {}

  lifecycle_rule = concat(
    [merge(
      {
        id                                     = "cleanup"
        enabled                                = true
        filter                                 = {}
        abort_incomplete_multipart_upload_days = 7
      },
      # Undo window for deleted/overwritten objects.
      local.versioning ? { noncurrent_version_expiration = { noncurrent_days = try(values.noncurrent_version_days, 30) } } : {},
      # Optional: delete current objects after N days (ephemeral data).
      try(values.expiration_days, null) == null ? {} : { expiration = { days = values.expiration_days } },
    )],
    # Optional: move rarely read objects to Glacier Instant Retrieval (~80% cheaper storage, still millisecond reads,
    # but $0.03/GB to read, 90-day minimum charge and objects under 128 KB billed as 128 KB).
    try(values.archive, null) == null ? [] : [{
      id         = "archive"
      enabled    = true
      filter     = { prefix = try(values.archive.prefix, "") }
      transition = [{ days = try(values.archive.days, 30), storage_class = "GLACIER_IR" }]
    }],
    # Optional: more rules in the module's lifecycle_rule format (e.g. tag-filtered transitions).
    try(values.extra_lifecycle_rules, []),
  )

  # dependency outputs are not readable from locals, so the origin list is built here.
  cors_rule = local.has_cors ? [{
    allowed_methods = ["GET", "HEAD", "PUT", "POST"]
    allowed_origins = concat(
      try(values.cors_site_path, null) != null ? [dependency.site.outputs.url] : [],
      try(values.extra_cors_origins, []),
    )
    allowed_headers = ["*"]
    expose_headers  = ["ETag"]
    max_age_seconds = 3000
  }] : []
  },
  # Optional: any other module input (e.g. inventory_configuration), merged last.
  try(values.extra_inputs, {}),
)
