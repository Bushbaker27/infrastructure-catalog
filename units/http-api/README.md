# http-api unit

Points straight at [terraform-aws-modules/apigateway-v2](https://registry.terraform.io/modules/terraform-aws-modules/apigateway-v2/aws).
An HTTP API whose routes all go to one Lambda and require a Cognito JWT, unless listed in `public_routes`. CORS (only if origins are given) is handled by API Gateway.
Default throttling (10 rps / 20 burst for the whole API) caps cost.

| Value | Required | Description |
|-------|----------|-------------|
| `name` | yes | API name. |
| `routes` | yes | Route keys, e.g. `["GET /photos"]`. |
| `function_path` | yes | Path to a `lambda-function` unit (with `allow_api_gateway = true`). |
| `auth_path` | one of | Path to a `cognito-spa-auth` unit in this stack. |
| `jwt` | one of | `{ issuer = "https://cognito-idp...", audience = ["<client id>"] }` for a pool in another account. |
| `site_path` | no | Path to a `static-site` unit, as a CORS origin. Leave out when the site serves the API at `/api/*` (static-site `api_path`): same origin, no CORS. |
| `extra_cors_origins` | no | e.g. `http://localhost:5173`. |
| `public_routes` | no | Route keys with no JWT, e.g. `["POST /stripe/webhook"]`. The function must check the caller itself (a webhook signature). A key also in `routes` stays signed-in. |
| `public_throttle_rate` / `public_throttle_burst` | no | Each public route's own limit. Default `2` / `5`. |
| `throttle_rate` / `throttle_burst` | no | Default `10` / `20`. |
| `domain` | no | `{ name = "api.example.com", zone_name = "example.com" }`: regional certificate + alias records; disables the execute-api URL. |
| `after` | no | Unit paths to apply first, e.g. `["../zone"]`. |

Outputs: the module's, e.g. `api_endpoint`, `api_id`.
