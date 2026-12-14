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

inputs = {
  name         = "${include.root.locals.account_id}-${values.name}"
  price_class  = try(values.price_class, "PriceClass_100")
  domain       = try(values.domain, null)
  spa_fallback = try(values.spa_fallback, false)
  api_endpoint = try(dependency.api.outputs.api_endpoint, null)
}
