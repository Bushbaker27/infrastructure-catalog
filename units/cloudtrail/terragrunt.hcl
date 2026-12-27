include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source                 = "../..//modules/cloudtrail"
  update_source_with_cas = true
}

inputs = {
  name           = values.name
  retention_days = try(values.retention_days, 365)
}
