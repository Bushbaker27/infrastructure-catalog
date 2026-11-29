include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

# Module resolves from the same catalog commit as this unit (CAS), so it has no separate ref.
terraform {
  source                 = "../..//modules/dummy"
  update_source_with_cas = true
}

inputs = {
  text = values.text
}
