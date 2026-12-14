# route53-delegation-set unit

A reusable delegation set: four Route 53 name servers that a hosted zone in the same account can be created with,
via the `delegation-sets` submodule of
[terraform-aws-modules/route53](https://registry.terraform.io/modules/terraform-aws-modules/route53/aws/6.5.1).

Use it for a zone delegated from a parent in another account. The parent's NS record is copied by hand once; because
the name servers belong to the set, not the zone, destroying and recreating the zone keeps them, so the parent never
needs updating. Terragrunt refuses to destroy this unit (`prevent_destroy`).

```hcl
unit "name_servers" {
  source = "git::https://github.com/Bushbaker27/infrastructure-catalog.git//units/route53-delegation-set?ref=units/route53-delegation-set/v1.0.0"
  path   = "name-servers"
  values = { name = "dev.example.com" }
}
```

Apply it alone first, then paste the name servers into the parent zone's NS record:

```bash
terragrunt stack generate
terragrunt run --working-dir .terragrunt-stack/name-servers -- apply
terragrunt run --working-dir .terragrunt-stack/name-servers -- output route53_delegation_set_name_servers
```

Outputs (maps keyed `this`): `route53_delegation_set_id`, `route53_delegation_set_name_servers`.
