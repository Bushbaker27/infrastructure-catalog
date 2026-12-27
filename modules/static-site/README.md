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
| `domain` | `object({ name, zone_name })` | `null` | Custom domain; zone must be in this account (`zone_name` defaults to `name`). Adds a us-east-1 certificate and A/AAAA aliases. |
| `spa_fallback` | `bool` | `false` | Serve `/index.html` for paths without a file extension (client-side routing), via a CloudFront Function on the S3 behavior only. |
| `api_endpoint` | `string` | `null` | HTTP API to serve at `/api/*` on the same domain (prefix stripped, no caching, all headers but Host forwarded). The frontend calls `/api/...`, so no CORS. |
| `content_security_policy` | `string` | `null` | `Content-Security-Policy` for the site's own files. Media always gets one that stops an uploaded file from running as the site. |
| `api_rate_limit_per_ip` | `number` | `null` | Requests to `/api/*` per IP per 5 minutes; more get a 429. Adds WAF: **$6 a month plus $0.60 per million requests** to the whole site. |

| Output | Description |
|--------|-------------|
| `url` | `https://<domain>` or `https://<id>.cloudfront.net` |
| `bucket_name` | Bucket for the build. |
| `distribution_id` | For invalidations. |
