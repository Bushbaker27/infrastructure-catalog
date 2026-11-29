include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "tfr:///terraform-aws-modules/apigateway-v2/aws?version=6.1.1"
}

dependency "function" {
  config_path  = values.function_path
  mock_outputs = { lambda_function_arn = "arn:aws:lambda:us-east-1:000000000000:function:mock" }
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

inputs = {
  name          = values.name
  protocol_type = "HTTP"

  # No custom domain yet: use the execute-api endpoint.
  create_domain_name    = false
  create_domain_records = false
  create_certificate    = false

  cors_configuration = {
    allow_origins = concat([dependency.site.outputs.url], try(values.extra_cors_origins, []))
    allow_methods = ["GET", "POST", "PUT", "DELETE"]
    allow_headers = ["authorization", "content-type"]
    max_age       = 3600
  }

  authorizers = {
    cognito = {
      name             = "cognito"
      authorizer_type  = "JWT"
      identity_sources = ["$request.header.Authorization"]
      jwt_configuration = {
        issuer   = dependency.auth.outputs.issuer
        audience = [dependency.auth.outputs.client_id]
      }
    }
  }

  # Explicit routes, not ANY /{proxy+}: CORS preflight (OPTIONS) must not hit the JWT authorizer.
  routes = { for route in values.routes : route => {
    authorization_type = "JWT"
    authorizer_key     = "cognito"
    integration = {
      uri                    = dependency.function.outputs.lambda_function_arn
      payload_format_version = "2.0"
    }
  } }

  # Cost guard: the whole API, not per client.
  stage_default_route_settings = {
    data_trace_enabled       = false
    detailed_metrics_enabled = false
    throttling_rate_limit    = try(values.throttle_rate, 10)
    throttling_burst_limit   = try(values.throttle_burst, 20)
  }
}
