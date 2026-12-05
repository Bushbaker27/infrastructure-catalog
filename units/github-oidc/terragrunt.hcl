include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source                 = "../..//modules/github-oidc"
  update_source_with_cas = true
}

locals {
  root = include.root.locals
}

inputs = {
  repositories = values.repositories
  # Same name root.hcl gives the state bucket.
  state_bucket      = "${local.root.account_id}-${local.root.aws_region}-terraform-state"
  apply_policy_arns = try(values.apply_policy_arns, { AdministratorAccess = "arn:aws:iam::aws:policy/AdministratorAccess" })
}
