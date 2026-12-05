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

inputs = {
  name         = "${include.root.locals.account_id}-${values.name}"
  price_class  = try(values.price_class, "PriceClass_100")
  domain       = try(values.domain, null)
  spa_fallback = try(values.spa_fallback, false)
}
