# static-site unit

Wraps [`modules/static-site`](../../modules/static-site). Bucket name is `<account_id>-<name>`.

| Value | Required | Description |
|-------|----------|-------------|
| `name` | yes | Name suffix. |
| `price_class` | no | Default `PriceClass_100`. |
| `domain` | no | `{ name = "app.example.com" }`; `zone_name` defaults to `name`. |
| `spa_fallback` | no | `true` for apps with client-side routes. |
| `api_path` | no | Path to an `http-api` unit to serve at `/api/*` on the same domain (frontend calls `/api/...`, no CORS). |
| `media_bucket_path` | no | Path to an `s3-bucket` unit served privately on the same domain, behind CloudFront signed cookies (see below). |
| `media_paths` | with media | Path patterns served from it, e.g. `["/users/*", "/thumbs/*"]`. The URL path is the object key. |
| `media_public_key` | with media | RSA 2048 public key (PEM) for the signed cookies. Keep the private half out of Terraform (see below). |
| `log_bucket_path` | no | Path to an `s3-bucket` unit for CloudFront standard logs (`cloudfront/`). Give it `extra_inputs = { control_object_ownership = true, object_ownership = "BucketOwnerPreferred" }` (logs are written with ACLs) and an `expiration_days`. |
| `content_security_policy` | no | `Content-Security-Policy` header for the site's own files. |
| `api_rate_limit_per_ip` | no | Requests to `/api/*` one IP may make in 5 minutes. Adds WAF: **$6 a month plus $0.60 per million requests**. |
| `after` | no | Unit paths to apply first, e.g. `["../zone"]`. |

Outputs: `url`, `bucket_name`, `distribution_id`, `media_key_group`.

## Private media

You make the key pair; the unit only takes the public half (`media_public_key`), registers it with CloudFront and
puts it in the key group `<account_id>-<name>-media`, which the media behaviors trust. Keep the private half where
the app reads it (e.g. an SSM SecureString you write yourself) and **never in Terraform**: state is readable by plan
roles, and refreshing a managed parameter reads it back. The app signs `CloudFront-Policy`, `CloudFront-Signature`
and `CloudFront-Key-Pair-Id` cookies; the key pair id is the first key in the group (`cloudfront:ListKeyGroups`).
Name the host exactly in the policy's `Resource` (`https://app.example.com/users/<id>/*`): a leading wildcard lets a
query string make any URL match. To rotate, make a new pair, store the private half, then change `media_public_key`.

The media bucket must let CloudFront read it. Its policy can't name this distribution (the site depends on the bucket),
so allow the account's distributions, in the bucket unit:

```hcl
extra_inputs = {
  attach_policy = true
  policy = jsonencode({ Version = "2012-10-17", Statement = [{
    Effect = "Allow", Principal = { Service = "cloudfront.amazonaws.com" }, Action = "s3:GetObject",
    Resource = "_S3_BUCKET_ARN_/*",
    Condition = { StringLike = { "AWS:SourceArn" = "arn:aws:cloudfront::_AWS_ACCOUNT_ID_:distribution/*" } },
  }] })
}
```
