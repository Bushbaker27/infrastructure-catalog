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
| `log_bucket_path` | no | Path to an `s3-bucket` unit for CloudFront standard logs (`cloudfront/`). Give it `extra_inputs = { control_object_ownership = true, object_ownership = "BucketOwnerPreferred" }` (logs are written with ACLs) and an `expiration_days`. |
| `after` | no | Unit paths to apply first, e.g. `["../zone"]`. |

Outputs: `url`, `bucket_name`, `distribution_id`, `media_key_parameter`.

## Private media

The unit generates an RSA signing key, registers its public half with CloudFront (a key group trusted by the media
behaviors) and stores `{ "keyPairId", "privateKey" }` in the SSM SecureString `/<account_id>-<name>/media-signing-key`.
The app reads it (`ssm:GetParameter`; the AWS managed `aws/ssm` key needs no KMS grant) and sets the
`CloudFront-Policy`, `CloudFront-Signature` and `CloudFront-Key-Pair-Id` cookies. Name the host exactly in the
policy's `Resource` (`https://app.example.com/users/<id>/*`): a leading wildcard lets a query string make any URL match.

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
