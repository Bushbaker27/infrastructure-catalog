include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source                 = "../..//modules/eventbridge-partner"
  update_source_with_cas = true
}

dependency "function" {
  config_path = values.function_path
  mock_outputs = {
    lambda_function_arn  = "arn:aws:lambda:us-east-1:000000000000:function:mock"
    lambda_function_name = "mock"
  }
}

inputs = {
  name              = values.name
  event_source_name = values.event_source_name
  event_pattern     = values.event_pattern
  function_arn      = dependency.function.outputs.lambda_function_arn
  function_name     = dependency.function.outputs.lambda_function_name
}
