# s3-bucket

Private S3 bucket: public access blocked, SSE-S3 (AWS default), optional versioning with a noncurrent-version
expiry, incomplete multipart cleanup, optional CORS for browser uploads with presigned URLs.
Not `force_destroy`: a bucket with objects in it will not be deleted.

| Input | Type | Default | Description |
|-------|------|---------|-------------|
| `name` | `string` | | Bucket name. |
| `versioning` | `bool` | `true` | Keep old versions. |
| `noncurrent_version_days` | `number` | `30` | How long old versions are kept. |
| `cors_allowed_origins` | `list(string)` | `[]` | Browser origins for CORS. |

| Output | Description |
|--------|-------------|
| `bucket_name` | Bucket name. |
| `bucket_arn` | Bucket ARN. |
