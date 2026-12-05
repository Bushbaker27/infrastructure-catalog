include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source                 = "../..//modules/org-account"
  update_source_with_cas = true
}

inputs = {
  name                    = values.name
  email                   = values.email
  parent_id               = try(values.parent_id, null)
  sso_user_name           = values.sso_user_name
  sso_permission_set_name = try(values.sso_permission_set_name, "AdministratorAccess")
  sso_group_name          = try(values.sso_group_name, null)
}
