include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "tfr:///terraform-aws-modules/route53/aws?version=6.5.1"
}

# Optional reusable delegation set (route53-delegation-set unit): the zone gets that set's name servers, which outlive it.
dependency "delegation_set" {
  enabled      = try(values.delegation_set_path, null) != null
  config_path  = try(values.delegation_set_path, "../name-servers")
  mock_outputs = { route53_delegation_set_id = { this = "N0000000000MOCK" } }
}

inputs = {
  name = values.name
  # false = add records to an existing zone, e.g. the one Route 53 made when the domain was registered.
  create_zone       = try(values.create_zone, true)
  delegation_set_id = try(dependency.delegation_set.outputs.route53_delegation_set_id["this"], null)
  # Pass-through, e.g. NS delegation: { dev = { type = "NS", ttl = 172800, records = [...] } }
  records = try(values.records, {})
}
