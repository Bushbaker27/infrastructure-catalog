include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source                 = "../..//modules/alarms"
  update_source_with_cas = true
}

inputs = {
  name   = values.name
  emails = values.emails
  alarms = values.alarms
}
