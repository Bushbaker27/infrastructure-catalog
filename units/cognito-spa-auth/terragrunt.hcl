include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source                 = "../..//modules/cognito-spa-auth"
  update_source_with_cas = true
}

dependency "site" {
  config_path  = values.site_path
  mock_outputs = { url = "https://mock.cloudfront.net" }
}

inputs = {
  name          = values.name
  domain_prefix = "${values.domain_prefix}-${include.root.locals.account_id}"
  # The SPA signs in and out at its root URL.
  callback_urls = concat(["${dependency.site.outputs.url}/"], try(values.extra_callback_urls, []))
}
