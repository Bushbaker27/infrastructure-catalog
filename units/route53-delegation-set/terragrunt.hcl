include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "tfr:///terraform-aws-modules/route53/aws//modules/delegation-sets?version=6.5.1"
}

# The parent zone's NS record (another account) points at these name servers: keep them through zone rebuilds.
prevent_destroy = true

inputs = {
  delegation_sets = { this = { reference_name = try(values.name, null) } }
}
