include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

# Separate unit because the function needs the bucket (env, IAM) and the notification needs both.
terraform {
  source = "tfr:///terraform-aws-modules/s3-bucket/aws//modules/notification?version=5.18.0"
}

dependency "bucket" {
  config_path = values.bucket_path
  mock_outputs = {
    s3_bucket_id  = "mock"
    s3_bucket_arn = "arn:aws:s3:::mock"
  }
}

dependency "function" {
  config_path = values.function_path
  mock_outputs = {
    lambda_function_arn  = "arn:aws:lambda:us-east-1:000000000000:function:mock"
    lambda_function_name = "mock"
  }
}

inputs = {
  bucket     = dependency.bucket.outputs.s3_bucket_id
  bucket_arn = dependency.bucket.outputs.s3_bucket_arn
  # Also grants S3 permission to invoke the function, scoped to this bucket.
  lambda_notifications = {
    function = {
      function_arn  = dependency.function.outputs.lambda_function_arn
      function_name = dependency.function.outputs.lambda_function_name
      events        = try(values.events, ["s3:ObjectCreated:*"])
      filter_prefix = try(values.filter_prefix, null)
    }
  }
}
