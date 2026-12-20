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

# Token issuer: a cognito-spa-auth unit in this stack (auth_path), or a pool in another account (jwt = { issuer, audience }).
dependency "auth" {
  enabled     = try(values.auth_path, null) != null
  config_path = try(values.auth_path, "../auth")
  mock_outputs = {
    issuer    = "https://cognito-idp.us-east-1.amazonaws.com/us-east-1_mock"
    client_id = "mock"
  }
}

# Optional CORS origin. Not needed when the site serves this API on its own domain (static-site api_path).
dependency "site" {
  enabled      = try(values.site_path, null) != null
  config_path  = try(values.site_path, "../site")
  mock_outputs = { url = "https://mock.cloudfront.net" }
}

# Optional ordering, e.g. after = ["../zone"] when the domain's zone is created in the same stack.
dependencies {
  paths = try(values.after, [])
}

locals {
  has_domain = try(values.domain, null) != null
}

inputs = {
  name          = values.name
  protocol_type = "HTTP"

  # Optional custom domain (zone in this account). Turning it on disables the execute-api endpoint.
  create_domain_name    = local.has_domain
  create_domain_records = local.has_domain
  create_certificate    = local.has_domain
  domain_name           = try(values.domain.name, "")
  hosted_zone_name      = try(values.domain.zone_name, null)

  # No origins (same-origin API) = no CORS configuration.
  cors_configuration = length(concat(try([dependency.site.outputs.url], []), try(values.extra_cors_origins, []))) == 0 ? null : {
    allow_origins = concat(try([dependency.site.outputs.url], []), try(values.extra_cors_origins, []))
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
        issuer   = try(values.jwt.issuer, dependency.auth.outputs.issuer)
        audience = try(values.jwt.audience, [dependency.auth.outputs.client_id])
      }
    }
  }

  # Explicit routes, not ANY /{proxy+}: a CORS preflight (OPTIONS), if any, must not hit the JWT authorizer.
  # public_routes (e.g. a webhook that checks its own signature) skip the JWT and get their own, lower throttle.
  # JWT routes are merged last, so a key in both lists stays signed-in: a typo can't open an app route.
  routes = merge(
    { for route in try(values.public_routes, []) : route => {
      authorization_type     = "NONE"
      throttling_rate_limit  = try(values.public_throttle_rate, 2)
      throttling_burst_limit = try(values.public_throttle_burst, 5)
      integration = {
        uri                    = dependency.function.outputs.lambda_function_arn
        payload_format_version = "2.0"
      }
    } },
    { for route in values.routes : route => {
      authorization_type = "JWT"
      authorizer_key     = "cognito"
      integration = {
        uri                    = dependency.function.outputs.lambda_function_arn
        payload_format_version = "2.0"
      }
    } },
  )

  # Cost guard: the whole API, not per client.
  stage_default_route_settings = {
    data_trace_enabled       = false
    detailed_metrics_enabled = false
    throttling_rate_limit    = try(values.throttle_rate, 10)
    throttling_burst_limit   = try(values.throttle_burst, 20)
  }
}
