# static-site unit

Wraps [`modules/static-site`](../../modules/static-site). Bucket name is `<account_id>-<name>`.

| Value | Required | Description |
|-------|----------|-------------|
| `name` | yes | Name suffix. |
| `price_class` | no | Default `PriceClass_100`. |
| `domain` | no | `{ name = "app.example.com", zone_name = "example.com" }` |
| `spa_fallback` | no | `true` for apps with client-side routes. |
| `after` | no | Unit paths to apply first, e.g. `["../zone"]`. |

Outputs: `url`, `bucket_name`, `distribution_id`.
