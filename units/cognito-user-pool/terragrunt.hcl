include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source                 = "../..//modules/cognito-user-pool"
  update_source_with_cas = true
}

inputs = {
  name              = values.name
  clients           = values.clients
  domain_prefix     = try(values.domain_prefix, null) == null ? null : "${values.domain_prefix}-${include.root.locals.account_id}"
  custom_domain     = try(values.custom_domain, null)
  mfa_configuration = try(values.mfa_configuration, "OPTIONAL")
  custom_attributes = try(values.custom_attributes, [])
}
