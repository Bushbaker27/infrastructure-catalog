# cognito-spa-auth unit

Wraps [`modules/cognito-spa-auth`](../../modules/cognito-spa-auth). Sign-in/out redirect is the site's root URL.

| Value                 | Required | Description                                    |
|-----------------------|----------|------------------------------------------------|
| `name`                | yes      | Pool name.                                     |
| `domain_prefix`       | yes      | Hosted UI prefix; `-<account_id>` is appended. |
| `site_path`           | yes      | Path to the `static-site` unit.                |
| `extra_callback_urls` | no       | e.g. `["http://localhost:5173/"]` for dev.     |

Outputs: `user_pool_id`, `client_id`, `issuer`, `domain_url`.
