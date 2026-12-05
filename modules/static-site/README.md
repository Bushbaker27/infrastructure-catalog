# static-site

Private S3 bucket served over HTTPS by CloudFront (origin access control, AWS managed security headers).
Composes [terraform-aws-modules/s3-bucket](https://registry.terraform.io/modules/terraform-aws-modules/s3-bucket/aws),
[terraform-aws-modules/cloudfront](https://registry.terraform.io/modules/terraform-aws-modules/cloudfront/aws) and,
for a custom domain, [terraform-aws-modules/acm](https://registry.terraform.io/modules/terraform-aws-modules/acm/aws);
it exists only because the bucket policy and the distribution reference each other.

Upload the build output yourself (`aws s3 sync`) and invalidate `distribution_id`.

| Input | Type | Default | Description |
|-------|------|---------|-------------|
| `name` | `string` | | Bucket name. |
| `price_class` | `string` | `PriceClass_100` | CloudFront price class. |
| `domain` | `object({ name, zone_name })` | `null` | Custom domain; zone must be in this account. Adds a us-east-1 certificate and A/AAAA aliases. |
| `spa_fallback` | `bool` | `false` | Serve `/index.html` for missing paths (client-side routing). |

| Output | Description |
|--------|-------------|
| `url` | `https://<domain>` or `https://<id>.cloudfront.net` |
| `bucket_name` | Bucket for the build. |
| `distribution_id` | For invalidations. |
