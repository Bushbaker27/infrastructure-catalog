# static-site

Private S3 bucket served over HTTPS by CloudFront (origin access control, default `*.cloudfront.net` certificate).
Composes [terraform-aws-modules/s3-bucket](https://registry.terraform.io/modules/terraform-aws-modules/s3-bucket/aws)
and [terraform-aws-modules/cloudfront](https://registry.terraform.io/modules/terraform-aws-modules/cloudfront/aws);
it exists only because the bucket policy and the distribution reference each other.

No client-side-routing fallback: the site is expected to live at `/`. Upload the build output yourself
(`aws s3 sync`) and invalidate `distribution_id`.

| Input | Type | Default | Description |
|-------|------|---------|-------------|
| `name` | `string` | | Bucket name. |
| `price_class` | `string` | `PriceClass_100` | CloudFront price class. |

| Output | Description |
|--------|-------------|
| `url` | `https://<id>.cloudfront.net` |
| `bucket_name` | Bucket for the build. |
| `distribution_id` | For invalidations. |
