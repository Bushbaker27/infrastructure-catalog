include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "tfr:///terraform-aws-modules/lambda/aws?version=8.13.3"
}

# Optional: one bucket the function can read, write and delete in (passed as BUCKET).
dependency "bucket" {
  enabled     = try(values.bucket_path, null) != null
  config_path = try(values.bucket_path, "../bucket")
  mock_outputs = {
    s3_bucket_id  = "mock"
    s3_bucket_arn = "arn:aws:s3:::mock"
  }
}

locals {
  root       = include.root.locals
  has_bucket = try(values.bucket_path, null) != null
}

inputs = {
  function_name = values.name
  # A list, not a string: source_path is type any, and a bare path is not a valid HCL expression via TF_VAR_.
  source_path                       = [values.source_dir] # zipped (and requirements.txt installed) by the module
  handler                           = values.handler
  runtime                           = try(values.runtime, "python3.13")
  architectures                     = ["arm64"]
  memory_size                       = try(values.memory_size, 256)
  timeout                           = try(values.timeout, 10)
  trigger_on_package_timestamp      = false # rebuild only when code changes
  cloudwatch_logs_retention_in_days = 30

  environment_variables = merge(
    try(values.environment, {}),
    local.has_bucket ? { BUCKET = dependency.bucket.outputs.s3_bucket_id } : {},
  )

  attach_policy_json = local.has_bucket
  policy_json = local.has_bucket ? jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Effect = "Allow", Action = ["s3:ListBucket"], Resource = dependency.bucket.outputs.s3_bucket_arn },
      { Effect = "Allow", Action = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"], Resource = "${dependency.bucket.outputs.s3_bucket_arn}/*" },
    ]
  }) : null

  # shortcut: any HTTP API in this account may invoke the function (avoids a lambda <-> api unit cycle);
  # pin source_arn to the API's execution ARN if an account ever hosts more than one app.
  create_current_version_allowed_triggers = false # publish = false, so there is no version to grant on
  allowed_triggers = try(values.allow_api_gateway, false) ? {
    apigateway = {
      service    = "apigateway"
      source_arn = "arn:aws:execute-api:${local.root.aws_region}:${local.root.account_id}:*/*/*"
    }
  } : {}
}
