# static-site unit

Wraps [`modules/static-site`](../../modules/static-site). Bucket name is `<account_id>-<name>`.

| Value | Required | Description |
|-------|----------|-------------|
| `name` | yes | Name suffix. |
| `price_class` | no | Default `PriceClass_100`. |

Outputs: `url`, `bucket_name`, `distribution_id`.
