# route53-zone unit

Public hosted zone (or records in an existing one) via
[terraform-aws-modules/route53](https://registry.terraform.io/modules/terraform-aws-modules/route53/aws/6.5.1).

```hcl
# Delegated zone in an app account, on a reusable delegation set (see route53-delegation-set) so its name servers,
# and the parent's NS record that copies them, survive the zone being destroyed and recreated.
unit "zone" {
  source = "git::https://github.com/Bushbaker27/infrastructure-catalog.git//units/route53-zone?ref=units/route53-zone/v1.1.0"
  path   = "zone"
  values = {
    name                = "dev.example.com"
    delegation_set_path = "../name-servers"
  }
}

# Records in an existing zone (parent zone created by domain registration).
unit "example_records" {
  source = "git::https://github.com/Bushbaker27/infrastructure-catalog.git//units/route53-zone?ref=units/route53-zone/v1.1.0"
  path   = "records/example.com"
  values = {
    name        = "example.com"
    create_zone = false
    records     = { dev = { type = "NS", ttl = 172800, records = ["ns-1.awsdns-00.org."] } }
  }
}
```

Outputs: `id`, `name_servers`. Changing `delegation_set_path` on an existing zone replaces the zone.
