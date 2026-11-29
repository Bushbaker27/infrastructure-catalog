# s3-bucket unit

Points straight at [terraform-aws-modules/s3-bucket](https://registry.terraform.io/modules/terraform-aws-modules/s3-bucket/aws)
(no wrapper module). Bucket name is `<account_id>-<name>`. Public access is blocked, non-TLS requests are denied,
incomplete multipart uploads are cleaned up after 7 days. Not `force_destroy`.

| Value | Required | Description |
|-------|----------|-------------|
| `name` | yes | Name suffix. |
| `versioning` | no | Default `true`. |
| `noncurrent_version_days` | no | Undo window for deletes when versioned. Default `30`. |
| `cors_site_path` | no | Path to a `static-site` unit; its URL is allowed for CORS. |
| `extra_cors_origins` | no | More origins, e.g. `http://localhost:5173`. |

Outputs: the module's, e.g. `s3_bucket_id`, `s3_bucket_arn`.
