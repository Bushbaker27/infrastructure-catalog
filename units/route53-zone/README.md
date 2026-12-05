# route53-zone unit

Public hosted zone (or records in an existing one) via
[terraform-aws-modules/route53](https://registry.terraform.io/modules/terraform-aws-modules/route53/aws/6.5.1).

```hcl
# Delegated zone in an app account. Copy its name_servers output into the parent zone's NS record.
unit "zone" {
  source = "git::https://github.com/Bushbaker27/infrastructure-catalog.git//units/route53-zone?ref=units/route53-zone/v1.0.0"
  path   = "zone"
  values = { name = "dev.example.com" }
}

# Records in an existing zone (parent zone created by domain registration).
unit "example_records" {
  source = "git::https://github.com/Bushbaker27/infrastructure-catalog.git//units/route53-zone?ref=units/route53-zone/v1.0.0"
  path   = "records/example.com"
  values = {
    name        = "example.com"
    create_zone = false
    records     = { dev = { type = "NS", ttl = 172800, records = ["ns-1.awsdns-00.org."] } }
  }
}
```

Outputs: `id`, `name_servers`.
