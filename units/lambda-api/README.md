# lambda-api unit

Wraps [`modules/lambda-api`](../../modules/lambda-api): a JWT-protected API whose function can read, write and
delete objects in one bucket (passed to it as `BUCKET`).

| Value | Required | Description |
|-------|----------|-------------|
| `name` | yes | Resource name. |
| `source_dir` | yes | Absolute code dir, e.g. `"${get_repo_root()}/backend/src"`. |
| `handler` | yes | e.g. `app.handler`. |
| `routes` | yes | Route keys. |
| `auth_path` | yes | Path to a `cognito-spa-auth` unit. |
| `site_path` | yes | Path to a `static-site` unit (CORS origin). |
| `bucket_path` | yes | Path to an `s3-bucket` unit. |
| `runtime` | no | Default `python3.13`. |
| `environment` | no | Extra env vars. |
| `extra_cors_origins` | no | e.g. `http://localhost:5173`. |

Outputs: `api_url`, `function_name`.
