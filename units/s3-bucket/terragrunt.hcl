include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source                 = "../..//modules/s3-bucket"
  update_source_with_cas = true
}

# Optional: allow browser uploads from a static-site unit's URL.
dependency "site" {
  enabled      = try(values.cors_site_path, null) != null
  config_path  = try(values.cors_site_path, "../site")
  mock_outputs = { url = "https://mock.cloudfront.net" }
}

inputs = {
  # Account id prefix keeps global bucket names unique.
  name                    = "${include.root.locals.account_id}-${values.name}"
  versioning              = try(values.versioning, true)
  noncurrent_version_days = try(values.noncurrent_version_days, 30)
  cors_allowed_origins = concat(
    try(values.cors_site_path, null) != null ? [dependency.site.outputs.url] : [],
    try(values.extra_cors_origins, []),
  )
}
