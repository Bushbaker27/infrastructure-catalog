# http-api unit

Points straight at [terraform-aws-modules/apigateway-v2](https://registry.terraform.io/modules/terraform-aws-modules/apigateway-v2/aws).
An HTTP API whose routes all go to one Lambda and all require a Cognito JWT. CORS is handled by API Gateway.
Default throttling (10 rps / 20 burst for the whole API) caps cost.

| Value | Required | Description |
|-------|----------|-------------|
| `name` | yes | API name. |
| `routes` | yes | Route keys, e.g. `["GET /photos"]`. |
| `function_path` | yes | Path to a `lambda-function` unit (with `allow_api_gateway = true`). |
| `auth_path` | one of | Path to a `cognito-spa-auth` unit in this stack. |
| `jwt` | one of | `{ issuer = "https://cognito-idp...", audience = ["<client id>"] }` for a pool in another account. |
| `site_path` | yes | Path to a `static-site` unit (CORS origin). |
| `extra_cors_origins` | no | e.g. `http://localhost:5173`. |
| `throttle_rate` / `throttle_burst` | no | Default `10` / `20`. |
| `domain` | no | `{ name = "api.example.com", zone_name = "example.com" }`: regional certificate + alias records; disables the execute-api URL. |
| `after` | no | Unit paths to apply first, e.g. `["../zone"]`. |

Outputs: the module's, e.g. `stage_invoke_url`, `api_id`.
