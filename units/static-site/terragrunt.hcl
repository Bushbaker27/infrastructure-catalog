include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source                 = "../..//modules/static-site"
  update_source_with_cas = true
}

inputs = {
  name        = "${include.root.locals.account_id}-${values.name}"
  price_class = try(values.price_class, "PriceClass_100")
}
