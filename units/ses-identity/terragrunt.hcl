include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source                 = "../..//modules/ses-identity"
  update_source_with_cas = true
}

# Optional ordering, e.g. after = ["../zone"] when the domain's zone is created in the same stack.
dependencies {
  paths = try(values.after, [])
}

inputs = {
  domain              = values.domain
  zone_name           = try(values.zone_name, null)
  mail_from_subdomain = try(values.mail_from_subdomain, "mail")
  dmarc_policy        = try(values.dmarc_policy, "none")
}
