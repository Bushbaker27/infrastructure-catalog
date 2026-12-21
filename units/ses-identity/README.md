# ses-identity unit

Wraps [`modules/ses-identity`](../../modules/ses-identity): an SES sending domain with Easy DKIM, MAIL FROM and
DMARC records in a Route 53 zone in the same account.

| Value | Required | Description |
|-------|----------|-------------|
| `domain` | yes | Domain to send from. |
| `zone_name` | no | Zone that holds the records. Default: the domain. |
| `mail_from_subdomain` | no | Default `"mail"`. |
| `dmarc_policy` | no | Default `"none"`. |
| `after` | no | Units to apply first, e.g. `["../zone"]`. |

```hcl
unit "mail" {
  source = "git::https://github.com/Bushbaker27/infrastructure-catalog.git//units/ses-identity?ref=units/ses-identity/v1.0.0"
  path   = "mail"
  values = { domain = "photos.example.com", after = ["../zone"] }
}
```
