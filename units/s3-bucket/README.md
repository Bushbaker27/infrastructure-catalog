# s3-bucket unit

Wraps [`modules/s3-bucket`](../../modules/s3-bucket). Bucket name is `<account_id>-<name>`.

| Value | Required | Description |
|-------|----------|-------------|
| `name` | yes | Name suffix. |
| `versioning` | no | Default `true`. |
| `noncurrent_version_days` | no | Default `30`. |
| `cors_site_path` | no | Path to a `static-site` unit; its URL is allowed for CORS. |
| `extra_cors_origins` | no | More origins, e.g. `http://localhost:5173`. |

Outputs: `bucket_name`, `bucket_arn`.
