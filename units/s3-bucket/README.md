# s3-bucket unit

Points straight at [terraform-aws-modules/s3-bucket](https://registry.terraform.io/modules/terraform-aws-modules/s3-bucket/aws)
(no wrapper module). Bucket name is `<account_id>-<name>`. Public access is blocked, non-TLS requests are denied,
incomplete multipart uploads are cleaned up after 7 days. Not `force_destroy`.

| Value | Required | Description |
|-------|----------|-------------|
| `name` | yes | Name suffix. |
| `versioning` | no | Default `true`. |
| `noncurrent_version_days` | no | Undo window for deletes when versioned. Default `30`. |
| `sse_kms` | no | `true` = SSE-KMS with bucket keys. Default `false` (SSE-S3). |
| `kms_key_arn` | no | Customer managed key for `sse_kms`; unset = AWS managed `aws/s3`. |
| `expiration_days` | no | Delete current objects after N days. |
| `cors_site_path` | no | Path to a `static-site` unit; its URL is allowed for CORS. |
| `extra_cors_origins` | no | More origins, e.g. `http://localhost:5173`. |
| `archive` | no | `{ prefix = "users/", days = 30 }`: move objects under `prefix` to Glacier Instant Retrieval after `days`. Reads cost $0.03/GB and there is a 90-day minimum charge, so keep often-read objects (thumbnails) outside `prefix`. |
| `extra_lifecycle_rules` | no | More rules in the module's `lifecycle_rule` format, added after the built-in ones. E.g. tag-filtered transitions: `{ id = "deep", enabled = true, filter = { prefix = "users/", tags = { tier = "deep" } }, transition = [{ days = 0, storage_class = "DEEP_ARCHIVE" }] }`. When rules overlap, S3 applies the transition to the cheapest class. |
| `extra_inputs` | no | Any other module input, merged last (e.g. `inventory_configuration`). |

Outputs: the module's, e.g. `s3_bucket_id`, `s3_bucket_arn`.
