# static-site unit

Wraps [`modules/static-site`](../../modules/static-site). Bucket name is `<account_id>-<name>`.

| Value | Required | Description |
|-------|----------|-------------|
| `name` | yes | Name suffix. |
| `price_class` | no | Default `PriceClass_100`. |
| `domain` | no | `{ name = "app.example.com" }`; `zone_name` defaults to `name`. |
| `spa_fallback` | no | `true` for apps with client-side routes. |
| `api_path` | no | Path to an `http-api` unit to serve at `/api/*` on the same domain (frontend calls `/api/...`, no CORS). |
| `after` | no | Unit paths to apply first, e.g. `["../zone"]`. |

Outputs: `url`, `bucket_name`, `distribution_id`.
