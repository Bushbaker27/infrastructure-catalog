include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source                 = "../..//modules/budget"
  update_source_with_cas = true
}

inputs = {
  name                = values.name
  limit_usd           = values.limit_usd
  emails              = values.emails
  actual_thresholds   = try(values.actual_thresholds, [80, 100])
  forecast_thresholds = try(values.forecast_thresholds, [100])
}
