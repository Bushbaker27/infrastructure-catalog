# route53-domain unit

```hcl
unit "domain_example" {
  source = "git::https://github.com/Bushbaker27/infrastructure-catalog.git//units/route53-domain?ref=units/route53-domain/v1.0.0"
  path   = "domains/example.com"
  values = {
    domain_name = "example.com"
    contact     = local.contacts.registrant # from a gitignored *.local.json, never committed
  }
}
```
