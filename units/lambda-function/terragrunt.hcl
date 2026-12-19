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

# Optional: one DynamoDB table (dynamodb-table unit), passed as TABLE.
dependency "table" {
  enabled     = try(values.table_path, null) != null
  config_path = try(values.table_path, "../table")
  mock_outputs = {
    dynamodb_table_id  = "mock"
    dynamodb_table_arn = "arn:aws:dynamodb:us-east-1:000000000000:table/mock"
  }
}

locals {
  root       = include.root.locals
  has_bucket = try(values.bucket_path, null) != null
  has_table  = try(values.table_path, null) != null
  # Object-level actions on the bucket; ListBucket is added when s3:ListBucket is in the list.
  bucket_actions = try(values.bucket_actions, ["s3:ListBucket", "s3:GetObject", "s3:PutObject", "s3:DeleteObject"])
  table_actions  = try(values.table_actions, ["dynamodb:GetItem", "dynamodb:PutItem", "dynamodb:UpdateItem"])
}

inputs = merge({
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
    local.has_table ? { TABLE = dependency.table.outputs.dynamodb_table_id } : {},
  )

  attach_policy_json = local.has_bucket || local.has_table
  policy_json = local.has_bucket || local.has_table ? jsonencode({
    Version = "2012-10-17"
    Statement = concat(
      local.has_bucket && contains(local.bucket_actions, "s3:ListBucket") ? [
        { Effect = "Allow", Action = ["s3:ListBucket"], Resource = dependency.bucket.outputs.s3_bucket_arn },
      ] : [],
      local.has_bucket && length(setsubtract(local.bucket_actions, ["s3:ListBucket"])) > 0 ? [
        { Effect = "Allow", Action = [for a in local.bucket_actions : a if a != "s3:ListBucket"], Resource = "${dependency.bucket.outputs.s3_bucket_arn}/*" },
      ] : [],
      local.has_table ? [
        # The table and its indexes: Query on an index is authorized against table/<name>/index/<index>.
        { Effect = "Allow", Action = local.table_actions, Resource = [dependency.table.outputs.dynamodb_table_arn, "${dependency.table.outputs.dynamodb_table_arn}/index/*"] },
      ] : [],
    )
  }) : null

  # Optional: more permissions, in the module's policy_statements format, e.g.
  # { key = { effect = "Allow", actions = ["ssm:GetParameter"], resources = ["arn:aws:ssm:...:parameter/x"] } }
  attach_policy_statements = length(try(values.policy_statements, {})) > 0
  policy_statements        = try(values.policy_statements, {})

  # shortcut: any HTTP API in this account may invoke the function (avoids a lambda <-> api unit cycle);
  # pin source_arn to the API's execution ARN if an account ever hosts more than one app.
  create_current_version_allowed_triggers = false # publish = false, so there is no version to grant on
  allowed_triggers = try(values.allow_api_gateway, false) ? {
    apigateway = {
      service    = "apigateway"
      source_arn = "arn:aws:execute-api:${local.root.aws_region}:${local.root.account_id}:*/*/*"
    }
  } : {}
  },
  # Optional: any other module input (e.g. logging_log_format = "JSON"), merged last.
  try(values.extra_inputs, {}),
)
