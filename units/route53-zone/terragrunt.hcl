include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "tfr:///terraform-aws-modules/route53/aws?version=6.5.1"
}

inputs = {
  name = values.name
  # false = add records to an existing zone, e.g. the one Route 53 made when the domain was registered.
  create_zone = try(values.create_zone, true)
  # Pass-through, e.g. NS delegation: { dev = { type = "NS", ttl = 172800, records = [...] } }
  records = try(values.records, {})
}
