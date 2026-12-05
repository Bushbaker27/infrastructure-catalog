include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source                 = "../..//modules/route53-domain"
  update_source_with_cas = true
}

inputs = {
  domain_name = values.domain_name
  contact     = values.contact
}
