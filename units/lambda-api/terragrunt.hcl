include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source                 = "../..//modules/lambda-api"
  update_source_with_cas = true
}

dependency "auth" {
  config_path = values.auth_path
  mock_outputs = {
    issuer    = "https://cognito-idp.us-east-1.amazonaws.com/us-east-1_mock"
    client_id = "mock"
  }
}

dependency "site" {
  config_path  = values.site_path
  mock_outputs = { url = "https://mock.cloudfront.net" }
}

dependency "bucket" {
  config_path = values.bucket_path
  mock_outputs = {
    bucket_name = "mock"
    bucket_arn  = "arn:aws:s3:::mock"
  }
}

inputs = {
  name               = values.name
  source_dir         = values.source_dir
  handler            = values.handler
  runtime            = try(values.runtime, "python3.13")
  routes             = values.routes
  environment        = merge(try(values.environment, {}), { BUCKET = dependency.bucket.outputs.bucket_name })
  jwt_issuer         = dependency.auth.outputs.issuer
  jwt_audience       = [dependency.auth.outputs.client_id]
  cors_allow_origins = concat([dependency.site.outputs.url], try(values.extra_cors_origins, []))
  policy_json = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Effect = "Allow", Action = ["s3:ListBucket"], Resource = dependency.bucket.outputs.bucket_arn },
      { Effect = "Allow", Action = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"], Resource = "${dependency.bucket.outputs.bucket_arn}/*" },
    ]
  })
}
