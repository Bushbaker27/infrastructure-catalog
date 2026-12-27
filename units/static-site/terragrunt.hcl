include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source                 = "../..//modules/static-site"
  update_source_with_cas = true
}

# Optional ordering, e.g. after = ["../zone"] when the domain's zone is created in the same stack.
dependencies {
  paths = try(values.after, [])
}

# Optional same-origin API: an http-api unit served at /api/* on this site's domain.
dependency "api" {
  enabled      = try(values.api_path, null) != null
  config_path  = try(values.api_path, "../api")
  mock_outputs = { api_endpoint = "https://mock.execute-api.us-east-1.amazonaws.com" }
}

# Optional private media (an s3-bucket unit) at media_paths, e.g. ["/users/*", "/thumbs/*"], behind signed cookies
# made with the private half of media_public_key.
dependency "media" {
  enabled      = try(values.media_bucket_path, null) != null
  config_path  = try(values.media_bucket_path, "../media")
  mock_outputs = { s3_bucket_bucket_regional_domain_name = "mock.s3.us-east-1.amazonaws.com" }
}

# Optional bucket (an s3-bucket unit with ACLs enabled) for CloudFront standard logs.
dependency "logs" {
  enabled      = try(values.log_bucket_path, null) != null
  config_path  = try(values.log_bucket_path, "../logs")
  mock_outputs = { s3_bucket_bucket_domain_name = "mock.s3.amazonaws.com" }
}

inputs = {
  name         = "${include.root.locals.account_id}-${values.name}"
  price_class  = try(values.price_class, "PriceClass_100")
  domain       = try(values.domain, null)
  spa_fallback = try(values.spa_fallback, false)

  content_security_policy = try(values.content_security_policy, null)
  api_rate_limit_per_ip   = try(values.api_rate_limit_per_ip, null)

  # A disabled dependency still returns its mock_outputs, so check the value, not try().
  api_endpoint = try(values.api_path, null) == null ? null : dependency.api.outputs.api_endpoint
  media = try(values.media_bucket_path, null) == null ? null : {
    bucket_regional_domain_name = dependency.media.outputs.s3_bucket_bucket_regional_domain_name
    path_patterns               = values.media_paths
    public_key_pem              = values.media_public_key
  }
  log_bucket = try(values.log_bucket_path, null) == null ? null : dependency.logs.outputs.s3_bucket_bucket_domain_name
}
