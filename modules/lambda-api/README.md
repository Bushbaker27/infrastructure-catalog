# lambda-api

One Lambda function (arm64, zipped from `source_dir`) behind an API Gateway HTTP API. Every route requires a valid
JWT (e.g. a Cognito access token); CORS is handled by API Gateway. Default throttling (10 rps / 20 burst) caps cost.

| Input | Type | Default | Description |
|-------|------|---------|-------------|
| `name` | `string` | | Resource name. |
| `source_dir` | `string` | | Code directory to zip. |
| `handler` | `string` | | e.g. `app.handler`. |
| `runtime` | `string` | `python3.13` | Lambda runtime. |
| `memory_size` / `timeout` | `number` | `256` / `10` | Function sizing. |
| `environment` | `map(string)` | `{}` | Env vars. |
| `policy_json` | `string` | `null` | Inline role policy. |
| `routes` | `list(string)` | | Route keys. |
| `jwt_issuer` / `jwt_audience` | | | JWT authorizer config. |
| `cors_allow_origins` | `list(string)` | | Allowed origins. |
| `log_retention_days` | `number` | `30` | Log retention. |
| `throttle_rate` / `throttle_burst` | `number` | `10` / `20` | API throttling. |

| Output | Description |
|--------|-------------|
| `api_url` | API base URL. |
| `function_name` | Function name. |
